# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class SignatureList < Data.define(:members)
      def blocks = ItemList.new(type: :bullet, items:).blocks

      private def items = members.map { [SignatureLine.new(member: it).node] }
    end
  end
end
