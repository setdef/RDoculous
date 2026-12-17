# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated < Theme
      FOLDER = File.expand_path("templated", __dir__)

      HEAD = "#{FOLDER}/_head.rhtml"

      THEME_SCRIPT = "#{FOLDER}/theme.js"

      ALIKI_SCRIPTS = %w[search_navigation.js search_ranker.js search_controller.js c_highlighter.js bash_highlighter.js].freeze

      def self.folder = File.expand_path(basename, __dir__)

      def self.style_sheets = [CodeColors::STYLE_SHEET, "#{folder}/#{basename}.css"]

      def self.linked_style_sheets(docs) = style_sheets.map { docs.join(File.basename(it)) }

      def self.scripts = [THEME_SCRIPT]

      def self.assets = ["#{folder}/fonts", CodeColors::NOTICE]

      def self.partials(_store) = Partials.new(changed: Hash.new)

      def initialize(store, options, look, part)
        super
        # Aliki's scripts come from Aliki's folder, so they're found before the
        # theme's folder takes its place.
        @aliki_scripts = ALIKI_SCRIPTS.map { "#{@template_dir}/js/#{it}" }
        @template_dir = Pathname(self.class.folder)
      end

      def write_style_sheet
        super
        theme = self.class
        install([*@aliki_scripts, *theme.scripts], "js")
        install(theme.assets, ".")
      end

      def project = look.name

      def versions = Versions.new(switcher)

      def class_index(prefix, current) = ClassIndex.new(grouped: group_classes_by_namespace_for_sidebar(classes), prefix:, current: current&.full_name.to_s)

      private def install(files, folder)
        FileUtils.mkdir_p(folder, noop: dry_run)
        FileUtils.cp_r(files, folder, noop: dry_run)
      end
    end
  end
end
