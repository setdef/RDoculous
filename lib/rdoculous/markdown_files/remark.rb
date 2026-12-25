# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module MarkdownFiles
    class Remark < Data.define(:member)
      def nodes = [member.remark].compact.flat_map { [Nodes.text(" ("), Nodes.code(it), Nodes.text(")")] }
    end
  end
end
