# frozen_string_literal: true

module RDoculous
  class HtmlPage
    def self.read(folder, path) = new(path:, html: File.read(File.join(folder, path)))

    attr_reader :path, :anchors

    def initialize(path:, html:)
      @path = path
      @tags = Tag.all(html)
      @anchors = @tags.flat_map(&:anchors).to_set
    end

    def hrefs = @tags.filter_map(&:href)

    def links = hrefs.map { Link.new(page: path, href: it) }
  end
end
