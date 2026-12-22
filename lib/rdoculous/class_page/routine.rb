# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Routine < Member
      def signatures = CallSeq.new(code_object:).lines.map { Signature.of(code_object.name, it) }

      def notations = signatures.map { "#{sigil}#{it}" }

      def remark = visibility.then { it unless it == "public" }

      def described? = !code_object.skip_description?

      def relations = [*(described? ? [*super, others.of_text] : []), *others.of_name]

      private def others = RoutineRelations.new(method: code_object)

      private def visibility = code_object.visibility.to_s
    end
  end
end
