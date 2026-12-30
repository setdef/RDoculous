# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class List < Data.define(:set, :entries)
      TEMPLATE = IndexTemplate.new(path: nil, erb: Template.read("gem_set/list.html.erb"))

      FOLDER = SharedFiles::BesideTheSite::FOLDER

      # What a template needs for RDoculous's script.
      SCRIPT = { libraries: FOLDER.join(Libraries::NAME), script: FOLDER.copy_of(Theme::SCRIPT) }.freeze

      def name = settings.name || File.basename(set.root)

      def title = "#{name} documentation"

      def settings = set.outside.settings

      def template = set.outside.list_template

      def in_order = entries.sort_by(&:order)

      def style(folder) = settings.appearance.flat_style(folder)

      def address = settings.canonical_root.address(SiteFolder::ROOT, Page::MAIN)
    end
  end
end
