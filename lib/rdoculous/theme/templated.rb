# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated < Theme
      FOLDER = File.expand_path("templated", __dir__)

      HEAD = "#{FOLDER}/_head.rhtml"

      THEME_SCRIPT = "#{FOLDER}/theme.js"

      ALIKI_SCRIPTS = %w[search_navigation.js search_ranker.js search_controller.js c_highlighter.js bash_highlighter.js].freeze

      def self.folder = File.expand_path(basename, __dir__)

      def self.style_sheets = []

      def self.shared_style_sheets = [CodeColors::STYLE_SHEET, "#{folder}/#{basename}.css"]

      def self.linked_style_sheets(_docs) = shared_style_sheets.map { Shared::FOLDER.join(File.basename(it)) }

      def self.scripts = [THEME_SCRIPT]

      # The style sheets sit with the fonts because a browser reads a font's
      # URL in a style sheet from the style sheet's URL, so a style sheet in
      # each version's folder would need one path to the fonts at the site's
      # root and another in a version's folder.
      def self.beside_versions = [Shared.new([*shared_style_sheets, CodeColors::NOTICE, *scripts, "#{folder}/fonts"])]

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
        FileUtils.mkdir_p("js", noop: dry_run)
        FileUtils.cp(@aliki_scripts, "js", noop: dry_run)
      end

      def shared(prefix) = site_root(prefix).join(Shared::FOLDER.path)

      def project = look.name

      def versions = Versions.new(switcher)

      def class_index(prefix, current) = ClassIndex.new(grouped: group_classes_by_namespace_for_sidebar(classes), prefix:, current: current&.full_name.to_s)
    end
  end
end
