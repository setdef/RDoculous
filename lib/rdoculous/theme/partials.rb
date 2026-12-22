# frozen_string_literal: true

module RDoculous
  class Theme
    class Partials < Data.define(:changed)
      ALL = {
        "_header.rhtml" => ["_header.rhtml", "#{FOLDER}/_versions.rhtml", "#{FOLDER}/_user_content.rhtml", AlternateLinks::BUTTON],
        "_sidebar_pages.rhtml" => ["#{FOLDER}/_sidebar_pages.rhtml"],
        "_sidebar_classes.rhtml" => ["#{FOLDER}/_sidebar_classes.rhtml"],
      }.freeze

      CLASSLESS = ALL.merge("_sidebar_classes.rhtml" => Array.new).freeze

      def self.of(store) = new(changed: store.all_classes_and_modules.empty? ? CLASSLESS : ALL)

      def rendering(file_name) = changed.fetch(file_name, [file_name])
    end
  end
end
