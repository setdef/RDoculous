# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FrontParts < Data.define(:look, :template)
    def to_a = look.versions.empty? ? NoDocs.new(look:).to_a : listing

    private def listing = [page, MarkdownFiles::FrontPage.new(look:), llms_txt]

    private def page = Index.new(look:, template:)

    private def llms_txt = SiteFile.new(file: MarkdownFiles::FrontLlmsTxt.new(look:))
  end
end
