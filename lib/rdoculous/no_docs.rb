# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NoDocs < Data.define(:look)
    def to_a = [Page.new(look:), *files.map { SiteFile.new(file: it) }]

    private def files = [Text.new(path: MarkdownFiles::Counterpart.path(RDoculous::Page::MAIN), text: copy), Text.new(path: MarkdownFiles::LlmsTxt::PATH, text: llms_txt)]

    private def copy = MarkdownFiles::Manuscript.new(blocks: MarkdownFiles::Outline.titled("#{name} documentation", Notice.blocks)).text

    private def llms_txt = MarkdownFiles::LlmsTxt.new(title: name, summary: look.summary, lists: [Notice]).text

    private def name = look.name
  end
end
