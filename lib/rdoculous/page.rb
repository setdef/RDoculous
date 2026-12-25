# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "erb"

module RDoculous
  class Page < Data.define(:path, :title, :file)
    MAIN = "index.html"

    def self.of(file) = new(path: file.http_url, title: title(file), file: file.full_name)

    def self.title(file) = PageText.of(file).title || ERB::Util.h(file.page_name)

    def plain_title = HtmlPage::Ambiguity.guard(file) { PlainText.of(title) }

    def anchor_text(calls) = calls.apply(AnchorText.at(file, plain_title)).html(title)

    def named = AnchorText.at(file, File.basename(file))

    def folders = file.split("/")[0...-1].to_a

    def folder_at(depth) = folders[depth]
  end
end
