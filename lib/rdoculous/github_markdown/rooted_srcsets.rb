# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RootedSrcsets < RootedUrls
      def initialize = super("srcset")

      private def led(text) = HtmlPage::Srcset.new(text:).map_urls { super(it) }
    end
  end
end
