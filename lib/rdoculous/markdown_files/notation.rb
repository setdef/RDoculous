# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Notation < Data.define(:member)
      def name = [Nodes.code(member.code), *Remark.new(member:).nodes]

      def codes = CodeBlock.all({ "ruby" => member.signatures, "rbs" => member.types })
    end
  end
end
