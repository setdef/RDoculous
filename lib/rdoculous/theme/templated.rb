# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Templated < Theme
      FOLDER = File.expand_path("templated", __dir__)

      HEAD = "#{FOLDER}/_head.rhtml"

      THEME_SCRIPT = "#{FOLDER}/theme.js"

      FRONT_SCHEME_SCRIPT = "#{FOLDER}/front-scheme.js"

      ALIKI_SCRIPTS = %w[search_navigation.js search_ranker.js search_controller.js c_highlighter.js bash_highlighter.js].freeze

      def self.folder = File.expand_path(basename, __dir__)

      def self.style_sheets = []

      def self.shared_style_sheets = [CodeColors::STYLE_SHEET, "#{folder}/#{basename}.css"]

      def self.version_files = [SCRIPT, *Notices::ALL]

      def self.head_links(_docs, shared) = HeadLinks.new(scheme_scripts: Shared.paths([FRONT_SCHEME_SCRIPT], shared), style_sheets: Shared.paths(shared_style_sheets, shared))

      def self.scripts = [THEME_SCRIPT]

      def self.beside_versions
        # A browser reads a font's URL from its style sheet's, so together they
        # need one path, whatever folder a version is in.
        [Shared.new([*shared_style_sheets, Notices::RDOCULOUS, CodeColors::NOTICE, *scripts, FRONT_SCHEME_SCRIPT, "#{folder}/fonts"])]
      end

      def self.partials = Partials::NONE

      def initialize(store, options, look, part)
        super
        # Until the next line, @template_dir is Aliki's folder.
        @aliki_scripts = ALIKI_SCRIPTS.map { "#{@template_dir}/js/#{it}" }
        @template_dir = Pathname(self.class.folder)
      end

      def write_style_sheet
        super
        FileUtils.mkdir_p("js", noop: dry_run)
        FileUtils.cp(@aliki_scripts, "js", noop: dry_run)
      end

      # Each templated theme's class page has the actions in its markup.
      private def with_actions(klass) = klass

      def shared(prefix) = look.location.shared_from(prefix).join(Shared::FOLDER.path)

      def project = look.name

      def breakable(path) = h(path).gsub("/", "/<wbr>")

      def versions = Versions.new(switcher)

      def class_index(prefix, current) = ClassIndex.new(grouped: group_classes_by_namespace_for_sidebar(classes), prefix:, current: current&.full_name.to_s)
    end
  end
end
