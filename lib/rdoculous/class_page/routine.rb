# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Routine < Member
      def signatures = CallSeq.new(code_object:).lines.map { Signature.of(code_object.name, it) }

      def notations = signatures.map { "#{sigil}#{it}" }

      def remark = visibility.then { it unless it == "public" }

      private def visibility = code_object.visibility.to_s
    end
  end
end
