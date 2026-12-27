# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FolderFiles
    def initialize(root:, output:)
      @folder = RealFolder.of(root)
      @output = output
    end

    def root = @folder.path

    def place = "the project's folder"

    def hosting = NoHosting::NONE

    def surroundings = Surroundings::NONE

    def rdoc_options = RDocOptions.in(root)

    def listed = @listed ||= FolderListing.new(@folder, output: @output).to_a

    def doubtful = HiddenFiles

    def documented(options) = RDocFiles.new(folder: @folder, options:).to_a & listed

    def read(paths) = (listed & paths).to_h { [it, File.binread(File.join(root, it))] }
  end
end
