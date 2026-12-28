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

    def rdoc_options = RDocOptions.new(File.file?(options_file) ? File.binread(options_file) : "")

    def listed = @listed ||= FolderListing.new(@folder, output: @output).to_a

    def doubtful = HiddenFiles

    def read(paths) = (listed & paths).to_h { [it, File.binread(File.join(root, it))] }

    private def options_file = File.join(root, RDocOptions::PATH)
  end
end
