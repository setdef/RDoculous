# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated < Theme
      FOLDER = File.expand_path("templated", __dir__)

      CODE_COLORS = "#{FOLDER}/code-colors.css"

      CODE_COLORS_LICENSE = "#{FOLDER}/a11y-syntax-highlighting-license.txt"

      ALIKI_SCRIPTS = %w[search_navigation.js search_ranker.js search_controller.js c_highlighter.js bash_highlighter.js].freeze

      def self.linked_style_sheets = style_sheets.map { File.basename(it) }

      def self.partials(_store) = Partials.new(changed: Hash.new)

      def initialize(store, options, look, part)
        super
        @aliki_scripts = ALIKI_SCRIPTS.map { "#{@template_dir}/js/#{it}" }
        @template_dir = Pathname(self.class.folder)
      end

      def write_style_sheet
        super
        FileUtils.cp(@aliki_scripts, "js", noop: dry_run)
        FileUtils.cp_r(self.class.assets, ".", noop: dry_run)
      end

      def project = look.name

      def versions = Versions.new(switcher)

      def class_index(prefix, current) = ClassIndex.new(grouped: group_classes_by_namespace_for_sidebar(classes), prefix:, current: current&.full_name.to_s)
    end
  end
end
