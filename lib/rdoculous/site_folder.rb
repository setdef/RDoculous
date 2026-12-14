# frozen_string_literal: true

module RDoculous
  class SiteFolder < Data.define(:names)
    ROOT = new(names: [])

    def path = names.join("/")

    def in(site) = Pathname(site).join(*names)

    def join(page) = [*names, page].join("/")

    def root_from(prefix) = Pathname(prefix).join(*names.map { ".." })
  end
end
