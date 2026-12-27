# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module IncludedFiles
    def find_include_file(name) = super&.tap { raise Error, "#{page} includes #{name}, which is outside the version's files" unless @include_path.root.holds?(it) }

    private def page = @include_path.root.relative(@input_file_name)

    private def warn(message) = super(message.gsub(@input_file_name, page))
  end
end
