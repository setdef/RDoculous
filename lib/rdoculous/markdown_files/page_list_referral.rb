# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class PageListReferral < Referral
      private def lead = ", whose docs don't have this page: read "

      private def file = LlmsTxt::PATH

      private def name = "the list of their pages"
    end
  end
end
