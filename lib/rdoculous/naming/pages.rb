# frozen_string_literal: true

module RDoculous
  module Naming
    class Pages < Data.define(:calls)
      def closes_other_sections? = false

      def folder(path) = calls.folder(path)

      def page(page) = page.anchor_text(calls)
    end
  end
end
