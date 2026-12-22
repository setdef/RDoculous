# frozen_string_literal: true

module RDoculous
  module ClassPage
    class Constant < Member
      def self.title = "Constants"

      def self.listed_sigil = "::"

      def id = code_object.name

      # RDoc reads no types of a constant.
      def types = []

      private def sigil = "::"
    end
  end
end
