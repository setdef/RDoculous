# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Routine < Member
      def signatures = CallSeq.new(code_object:).lines.map { Signature.of(code_object.name, it) }

      def notations = signatures.map { "#{sigil}#{it}" }

      def remark = visibility.then { it unless it == "public" }

      def excerpts = Excerpt.all(code_object)

      def described? = !code_object.skip_description?

      def relations
        names = others.of_name
        described? ? [*super, others.of_text, *names] : names
      end

      private def others = RoutineRelations.new(method: code_object)

      private def visibility = code_object.visibility.to_s
    end
  end
end
