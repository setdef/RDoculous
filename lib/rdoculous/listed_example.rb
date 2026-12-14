# frozen_string_literal: true

module RDoculous
  class ListedExample < Data.define(:example, :title)
    def href(prefix) = "#{prefix}/#{example.page}"

    def order = [title.downcase, title, example.path]
  end
end
