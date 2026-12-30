# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Look < Data.define(:project, :switcher, :style, :sidebar, :location)
      def self.of(project, sheets, shared) = new(project: project.name, switcher: Switcher.of(project), style: project.appearance.style(sheets), sidebar: project.sidebar, location: Location.of(project, shared))

      def initialize(project:, switcher:, style: Style::DEFAULT, sidebar: Sidebar::DEFAULT, location: Location.new) = super

      def name = project.to_s

      def versions = switcher.versions

      def summary = switcher.shown.summary

      def neighbors = folder.root? ? switcher.links.reject(&:current) : []

      def folder = location.folder

      def address(page = "") = location.address(page)

      def shared_parts = location.shared.parts(style.theme)

      def showing(version, folder = version.folder) = in_version(version).with(location: location.of_version(version, folder))

      def knowing(latest) = with(switcher: switcher.knowing(latest.files))

      def factory(part) = Factory.new(style.theme, self, part)

      def pages(store) = RunPages.new(store:, sidebar:)

      def brand(title) = switcher.offers_choice? ? name : title

      def arguments(part) = ["--title", part.title(name), *style.arguments]

      private def in_version(version) = with(project: project.in(version), switcher: switcher.showing(version))
    end
  end
end
