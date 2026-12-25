# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

require "cgi/escape"

module RDoculous
  module PageLinks
    def gen_url(url, text) = super(led(FileLink.new(url: CGI.unescapeHTML(url), page: @from_path)) || url, text)

    private def led(link)
      # RDoc gives gen_url an escaped URL, and writes the one it gets as it is.
      (@context.store.linked_page(link) || link.unpaged)&.then { CGI.escapeHTML(it) }
    end
  end
end
