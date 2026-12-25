# frozen_string_literal: true

module RDoculous
  module Titled
    def with_under_title(html)
      formatter.put_under_title(html)
      self
    end
  end
end
