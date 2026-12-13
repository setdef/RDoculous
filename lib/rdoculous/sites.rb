# frozen_string_literal: true

module RDoculous
  class Sites < Data.define(:sections)
    def all = sections.filter_map(&:site)

    def inside(site, files) = files.select { |path, _| site_of(path) == site }

    def outside(files) = files.reject { |path, _| site_of(path) }

    def elsewhere(files) = all.flat_map { SitePages.new(site: it).all(inside(it, files)) }

    private def site_of(path) = sections.find { it.covers?(path) }&.site
  end
end
