# frozen_string_literal: true

module RDoculous
  module Documented
    def files = read(listed.select { sources.include?(it) })

    def main_page = sources.main_page
  end
end
