# frozen_string_literal: true

module RDoculous
  module RelativeUrl
    def self.between(page, path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)
  end
end
