# frozen_string_literal: true

module RDoculous
  module Documented
    def files = read(listed.select { documented?(it) })

    private def documented?(path) = Sources.include?(path) || main_page.selects?(path)
  end
end
