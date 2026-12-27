# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Documented
    def files = read(chosen_paths)

    def copies(paths) = read(publishable.among(paths))

    def given(paths) = read(publishable.given(paths))

    def publishable = PublishableFiles.new(listed:, sources:, withheld: WithheldFiles.new(doubtful:, documented:))

    def supplies = Supplies.of(self)

    def summary = Gemspecs.new(version: self).summary

    def main_page = sources.main_page.or(*rdoc_options.main_pages)

    # A choice goes through the settings' patterns for every file of a version,
    # and more than one question rests on it, so a version keeps its choice.
    private def chosen_paths = @chosen_paths ||= ChosenFiles.new(sources:, main_page:, documented:, doubtful:).among(listed)
  end
end
