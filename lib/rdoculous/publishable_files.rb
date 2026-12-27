# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class PublishableFiles < Data.define(:listed, :sources, :withheld)
    def initialize(listed:, sources:, withheld: WithheldFiles::NONE) = super

    def among(paths) = given(paths).reject { withheld.include?(it) }

    def given(paths) = (paths & listed).reject { sources.excludes?(it) }

    def withholds?(path) = withheld.include?(path) && given([path]).any?

    def from_project(path) = (path if among([PercentEscapes.read(path)]).any?)

    NONE = new(listed: [], sources: Sources::DEFAULT)
  end
end
