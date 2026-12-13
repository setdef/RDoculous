# frozen_string_literal: true

require "erb"

module RDoculous
  module Naming
    class Files < Data.define(:calls)
      def folder(path) = called(AnchorText.folder(path))

      def page(page) = ERB::Util.h(called(page.named))

      private def called(anchor) = calls.apply(anchor).verbatim
    end
  end
end
