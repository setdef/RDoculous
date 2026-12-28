# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module IncludedFiles
    # RDoc parses in the folder that has the version's files.
    def find_include_file(name) = super&.then { |file| FolderPath.new(File.realpath(".")).confine(file) { "#{@input_file_name} includes #{name}, which is outside the version's files" } }
  end
end
