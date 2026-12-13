# frozen_string_literal: true

module RDoculous
  class SitePages < Data.define(:site)
    PAGE = /\.md\z/i

    def all(files) = files.filter_map { |path, text| page(path, text) if PAGE.match?(path) }

    private def page(path, text) = Page.new(path: site.at(path), title: PageTitle.new(path:, text:).html, file: path)
  end
end
