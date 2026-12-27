# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module ListedSource
    def self.of(text, path, including) = FileTypes::RUBY.include?(path) ? RubySource.new(text:, path:, including:) : PlainSource.new(text:, path:)
  end
end
