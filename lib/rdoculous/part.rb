# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Part
    def label = version.label

    def title(name) = "#{name} #{label}"

    def options = version.rdoc_options.for_a_run.tap { it.place(self) }

    def choose(files, options) = Choice.new(part: with(documented: known(files)), options:).make

    def listing?(path) = sections.lists_file?(path)

    def reference?(path) = sections.reference?(path) && documented.include?(path)

    def surroundings = version.surroundings

    def publishable = version.publishable(documented)

    def excluded = version.excluded

    # A .document can list a file outside the version.
    private def known(files) = (files & version.listed).to_set

    private def sections = version.sources.sections
  end
end
