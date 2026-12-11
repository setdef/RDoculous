# frozen_string_literal: true

module RDoculous
  class Link < Data.define(:page, :href)
    def elsewhere? = url.elsewhere?

    def target = url.target

    def leads_within?(pages) = elsewhere? || lands?(pages.at(target), pages)

    def reaches?(anchors) = Fragment.of(href).reaches?(anchors)

    def to_s = "#{page} links to #{href}, which leads nowhere"

    private def lands?(found, pages) = found ? reaches?(found.anchors) : pages.file?(target)

    private def url = Url.new(text: href, page:)
  end
end
