# frozen_string_literal: true

module RDoculous
  class Switcher
    class Link < Data.define(:name, :folder, :current)
      def href(root) = root.join(folder, "index.html").to_s
    end
  end
end
