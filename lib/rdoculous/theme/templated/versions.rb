# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Versions
        def initialize(switcher) = @links = switcher.links

        def shown
          # The running head keeps its size, however many versions there are.
          @links & [@links.first, *@links.select(&:latest), *@links.select(&:current)]
        end

        def more? = shown.size < @links.size
      end
    end
  end
end
