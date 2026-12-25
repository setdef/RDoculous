# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Attribute < Member
      ACCESS = { "R" => "attr_reader", "W" => "attr_writer", "RW" => "attr_accessor" }.freeze

      def self.title = "Attributes"

      def self.listed_sigil = "#"

      def access = ACCESS.fetch(code_object.rw)

      alias remark access
    end
  end
end
