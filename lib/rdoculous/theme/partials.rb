# frozen_string_literal: true

module RDoculous
  class Theme
    class Partials < Data.define(:changed)
      ALL = {
        "_header.rhtml" => ["#{FOLDER}/_bar.rhtml", "#{FOLDER}/_user_content.rhtml", "#{FOLDER}/_untitled_index.rhtml"],
        "_sidebar_toggle.rhtml" => Array.new,
        "_aside_toc.rhtml" => ["#{FOLDER}/_aside.rhtml"],
        "_sidebar_pages.rhtml" => ["#{FOLDER}/_sidebar_pages.rhtml"],
        "_sidebar_classes.rhtml" => ["#{FOLDER}/_sidebar_classes.rhtml"],
      }.freeze

      CLASSLESS = ALL.merge("_sidebar_classes.rhtml" => Array.new).freeze

      def self.of(store) = new(changed: store.all_classes_and_modules.empty? ? CLASSLESS : ALL)

      def rendering(file_name) = changed.fetch(file_name, [file_name])
    end
  end
end
