# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Versions
        def initialize(switcher) = @links = switcher.links

        def shown = @links & [@links.first, *@links.select(&:latest), *@links.select(&:current)]

        def more? = shown.size < @links.size
      end
    end
  end
end
