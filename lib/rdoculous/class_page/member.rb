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

      private def sigil = code_object.singleton ? "::" : "#"
    end
  end
end
