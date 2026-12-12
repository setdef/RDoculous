# frozen_string_literal: true

module RDoculous
  module Documented
    def files = read(listed.select { sources.include?(it) })

    def copies(paths) = read(paths.reject { sources.excludes?(it) })

    def main_page = sources.main_page
  end
end
