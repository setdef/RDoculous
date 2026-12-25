# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Relative < Data.define(:name, :path, :note)
      def initialize(name:, path: nil, note: nil) = super

      def self.full(code_object) = new(name: code_object.full_name, path: code_object.path)

      def self.short(method)
        # RDoc gives an alias that has no entry no parent, and no path.
        new(name: method.name, path: (method.path if method.parent))
      end
    end
  end
end
