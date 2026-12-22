# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Member < Data.define(:code_object)
      def self.all(code_objects) = code_objects.map { new(it) }

      def code = "#{sigil}#{code_object.name}"

      def id = code_object.aref

      def notations = [code]

      def types = code_object.type_signature_lines || code_object.store.rbs_signature_for(code_object) || []

      def remark = nil

      def excerpts = []

      def signatures = []

      def signed? = true

      def described? = true

      def relations = [origin]

      private def origin = Relation.full(origin_label, code_object.mixin_from)

      private def origin_label = code_object.singleton ? "Extended from" : "Included from"

      private def sigil = code_object.singleton ? "::" : "#"
    end
  end
end
