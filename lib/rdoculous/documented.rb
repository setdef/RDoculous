# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Documented
    def listed = revision.listed

    def read(paths) = revision.read(paths)

    def hosting = revision.hosting

    def surroundings = revision.surroundings

    def rdoc_options = revision.rdoc_options

    def files = read(sources.with(main_page:).among(listed))

    def copies(paths) = read(paths.reject { sources.excludes?(it) })

    def summary = Gemspecs.new(version: self).summary

    def main_page = sources.main_page.or(rdoc_options.main_page)
  end
end
