# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class SamePageReferral < Referral
      private def lead = ": read "

      private def file = look.switcher.latest_file(page).to_s

      private def name = "this page for #{latest.label}"
    end
  end
end
