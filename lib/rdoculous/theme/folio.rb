# frozen_string_literal: true

module RDoculous
  class Theme
    class Folio < Theme
      FOLDER = File.expand_path("folio", __dir__)

      STYLESHEET = "#{FOLDER}/folio.css"

      ASSETS = %w[fonts a11y-syntax-highlighting-license.txt].map { "#{FOLDER}/#{it}" }.freeze

      ALIKI_SCRIPTS = %w[search_navigation.js search_ranker.js search_controller.js c_highlighter.js bash_highlighter.js].freeze

      def self.style_sheet = STYLESHEET

      def self.linked_style_sheets = [File.basename(STYLESHEET)]

      def self.partials(_store) = Partials.new(changed: Hash.new)

      def initialize(store, options, look, part)
        super
        @aliki_scripts = ALIKI_SCRIPTS.map { "#{@template_dir}/js/#{it}" }
        @template_dir = Pathname(FOLDER)
      end

      def write_style_sheet
        super
        FileUtils.cp(@aliki_scripts, "js", noop: dry_run)
        FileUtils.cp_r(ASSETS, ".", noop: dry_run)
      end

      def project = look.name

      def versions = Versions.new(switcher)

      def class_index(prefix, current) = ClassIndex.new(grouped: group_classes_by_namespace_for_sidebar(classes), prefix:, current: current&.full_name.to_s)
    end
  end
end
