# frozen_string_literal: true

module RDoculous
  class FrontParts < Data.define(:look, :template)
    def to_a = [page, MarkdownFiles::FrontPage.new(look:), llms_txt]

    private def page = Index.new(look:, template:)

    private def llms_txt = SiteFile.new(file: MarkdownFiles::FrontLlmsTxt.new(look:))
  end
end
