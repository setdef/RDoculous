# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FolderFiles
    # Matches what Git keeps of a repository, which it lists among no project's
    # files. A remote's address there can hold a password.
    REPOSITORY = %r{(?:\A|/)\.git(?:/|\z)}

    def initialize(root:, output:)
      @folder = RealFolder.of(root)
      @outputs = [output].compact.select { File.exist?(it) }.map { RealFolder.of(it) }
    end

    def root = @folder.path

    def place = "the project's folder"

    def hosting = NoHosting::NONE

    def surroundings = Surroundings::NONE

    def rdoc_options = RDocOptions.in(root)

    def listed = @listed ||= paths.select { kept?(File.join(root, it)) }

    def doubtful = HiddenFiles

    def documented = @documented ||= among(RDocFiles.new(root, rdoc_options).to_a).to_set

    def among(files) = files.map { @folder.relative(it) } & listed

    def read(paths) = (listed & paths).to_h { [it, File.binread(File.join(root, it))] }

    private def paths = Dir.glob("**/*", File::FNM_DOTMATCH, base: root).grep_v(REPOSITORY)

    private def kept?(file) = File.file?(file) && inside?(File.realpath(file))

    private def inside?(file) = @folder.holds?(file) && @outputs.none? { it.holds?(file) }
  end
end
