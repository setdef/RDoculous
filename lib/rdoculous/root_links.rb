# frozen_string_literal: true

module RDoculous
  module RootLinks
    def gen_url(url, text) = super(root(url), text)

    def handle_RDOCLINK(url) = super(url.sub(FileLinks::IMAGE) { "rdoc-image:#{root(Regexp.last_match(1).to_s)}" })

    private def root(url) = RootUrl.new(text: url, page: @from_path).relative
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::RootLinks)
