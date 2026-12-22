# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class ClassNames < Data.define(:classes)
      def title = "Classes and Modules"

      def to_a = ordered.map { [it.path, it.full_name] }

      private def ordered
        # The sidebar's tree has Shop::Cart before Shop2.
        classes.sort_by { it.full_name.split("::") }
      end
    end
  end
end
