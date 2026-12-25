# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module IncludedFiles
    def find_include_file(name) = super&.tap { raise Error, "#{page} includes #{name}, which is outside the version's files" unless inside?(it) }

    private def inside?(file) = File.expand_path(file).start_with?(File.join(File.expand_path(root), ""))

    private def page = Pathname(@input_file_name).relative_path_from(root).to_s

    private def warn(message) = super(message.gsub(@input_file_name, page))

    private def root = @include_path.last
  end
end
