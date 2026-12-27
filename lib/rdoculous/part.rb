# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Part
    def label = version.label

    def stage(folder) = Stage.new(folder:, files:, main_page:, supplies: version.supplies)

    def title(name) = "#{name} #{label}"

    def options = version.rdoc_options.for_a_run.tap { it.place(self) }

    def listing?(path) = sections.lists_file?(path)

    def reference?(path) = sections.reference?(path) && (Sources.reference?(path) || !listing?(path))

    def surroundings = version.surroundings

    def read(paths) = version.read(paths)

    def pages_folder = version.rdoc_options.pages_folder

    def publishable = version.publishable
  end
end
