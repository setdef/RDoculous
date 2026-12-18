# frozen_string_literal: true

module RDoculous
  class Theme
    class Branding < Data.define(:options, :look)
      def titled(&) = holding(look.brand(options.title), &)

      private def holding(title)
        was = options.title
        options.title = title
        yield
      ensure
        options.title = was
      end
    end
  end
end
