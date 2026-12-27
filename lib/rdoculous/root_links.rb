# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module RootLinks
    # RDoc gives gen_url an escaped URL, and handle_RDOCLINK one that isn't.
    def gen_url(url, text) = super(HtmlPage::EscapedUrl.new(text: url).map { to_file(it) }, text)

    def handle_RDOCLINK(url) = super(RDocImage.new(text: url).map { to_file(it) })

    private def to_file(url) = @context.store.to_file(from_folder(url), @from_path)

    private def from_folder(url) = main? ? PageUrl.new(text: url, path: @from_path, file: @context).from_folder : url

    private def main? = @from_path == Page::MAIN
  end
end
