# frozen_string_literal: true

module RDoculous
  class LinklessHtml < RDoc::Markup::ToHtml
    def gen_url(_url, text) = text
  end
end
