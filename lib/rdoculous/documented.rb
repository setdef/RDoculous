# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Documented
    def given(paths) = read(publishable.given(paths))

    def publishable(documented = NoFile) = PublishableFiles.new(listed:, sources:, withheld: WithheldFiles.new(doubtful:, documented:))

    def chosen(documented, main_page) = ChosenFiles.new(sources:, main_page:, documented:, doubtful:).among(listed).sort

    def excluded = listed.select { sources.excludes?(it) }

    def summary = Gemspecs.new(version: self).summary

    def main_page = sources.main_page
  end
end
