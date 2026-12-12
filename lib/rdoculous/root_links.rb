# frozen_string_literal: true

module RDoculous
  module RootLinks
    def gen_url(url, text) = super(root(url), text)

    def handle_RDOCLINK(url) = super(rooted_image(url) || url)

    private def rooted_image(url) = url[FileLinks::IMAGE, 1]&.then { rooted_source(url, it) }

    private def rooted_source(url, source) = "rdoc-image:#{root(source)}#{url.delete_prefix("rdoc-image:#{source}")}"

    private def root(url) = RootUrl.new(text: FileUrl.new(text: url, folder:).from_root, page: version_page).relative

    private def folder = (@from_path == Page::MAIN) ? File.dirname(@context.full_name) : "."
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::RootLinks)
