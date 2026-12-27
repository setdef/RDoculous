# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module PageLinks
    # RDoc gives gen_url an escaped URL, and writes the one it gets as it is.
    def gen_url(url, text) = super(HtmlPage::EscapedUrl.new(text: url).map { led(it) }, text)

    private def led(url) = RDocLink.new(link: FileLink.new(url:, page: @from_path), store: @context.store).url
  end
end
