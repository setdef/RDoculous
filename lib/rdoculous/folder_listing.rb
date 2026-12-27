# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FolderListing
    # Matches what Git keeps of a repository, which it lists among no project's
    # files. A remote's address there can hold a password.
    REPOSITORY = %r{(?:\A|/)\.git(?:/|\z)}

    def initialize(folder, output:)
      @folder = folder
      @outputs = [output].compact.select { File.exist?(it) }.map { RealFolder.of(it) }
    end

    def to_a = paths.select { kept?(File.join(@folder.path, it)) }

    private def paths = Dir.glob("**/*", File::FNM_DOTMATCH, base: @folder.path).grep_v(REPOSITORY)

    private def kept?(file) = File.file?(file) && inside?(File.realpath(file))

    private def inside?(file) = @folder.holds?(file) && @outputs.none? { it.holds?(file) }
  end
end
