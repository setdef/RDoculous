# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Constant < Member
      def self.title = "Constants"

      def self.listed_sigil = "::"

      def id = code_object.name

      def types
        # RDoc has signatures of attributes and methods only.
        []
      end

      private def sigil = "::"
    end
  end
end
