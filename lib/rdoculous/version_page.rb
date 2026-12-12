# frozen_string_literal: true

module RDoculous
  module VersionPage
    # A link in RDoc's link: scheme to a path, which RDoc leads from the root
    # of the run's pages, not to a label on the page.
    LINK = /\Alink:([^#].*)/

    def parse_url(url) = url[LINK, 1]&.then { version_link(it) } || super

    private def version_link(path) = ["link", RDoc::Markup::ToHtml.gen_relative_url(version_page, path), nil]

    private def version_page = @context.store.options.in_version(@from_path)
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::VersionPage)
