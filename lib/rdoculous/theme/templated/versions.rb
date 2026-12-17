# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class Versions
        def initialize(switcher) = @links = switcher.links

        def shown
          # The running head shows the version listed first, usually trunk,
          # the latest release, and the version being read, beside one
          # another, and lists every version under "All versions" when there
          # are more. Twenty versions show as three links and a list, so the
          # head keeps its size.
          @links & [@links.first, *@links.select(&:latest), *@links.select(&:current)]
        end

        def more? = shown.size < @links.size
      end
    end
  end
end
