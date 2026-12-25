# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Look < Data.define(:name, :switcher, :style, :sidebar, :location)
      def self.of(project, sheets) = new(name: project.name, switcher: Switcher.of(project), style: project.style(sheets), sidebar: project.sidebar, location: Location.of(project))

      def initialize(name:, switcher:, style: Style::DEFAULT, sidebar: Sidebar::DEFAULT, location: Location.new) = super

      def versions = switcher.versions

      def summary = switcher.shown.summary

      def neighbors = folder.root? ? switcher.links.reject(&:current) : []

      def folder = location.folder

      def address(page = "") = location.address(page)

      def addressed? = location.addressed?

      def beside_versions = style.theme.beside_versions

      def showing(version, folder = version.folder) = with(switcher: switcher.showing(version), location: location.at(folder))

      def knowing(latest) = with(switcher: switcher.knowing(latest.files))

      def factory(part) = Factory.new(style.theme, self, part)

      def pages(store) = RunPages.new(store:, sidebar:)

      def brand(title) = switcher.offers_choice? ? name : title

      def arguments(part) = ["--title", part.title(name), *style.arguments]
    end
  end
end
