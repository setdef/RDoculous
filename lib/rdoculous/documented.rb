# frozen_string_literal: true

module RDoculous
  module Documented
    def files = read(listed.select { Sources.include?(it) })
  end
end
