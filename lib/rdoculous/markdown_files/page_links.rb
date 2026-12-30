# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  module MarkdownFiles
    class PageLinks < Data.define(:sanitizer)
      def unwrap_others(root) = Hyperlink.all(root).reject { keep?(it.url) }.each(&:unwrap)

      private def keep?(url) = sanitizer.clean(%(<a href="#{CGI.escapeHTML(url)}"></a>)).include?("href=")
    end
  end
end
