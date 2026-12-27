# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module IncludedFiles
    def find_include_file(name) = IncludeDirective.new(name:, page: @input_file_name, path: @include_path).found { super }

    private def warn(message) = super(message.gsub(@input_file_name, @include_path.root.relative(@input_file_name)))
  end
end
