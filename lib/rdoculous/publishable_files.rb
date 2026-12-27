# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class PublishableFiles < Data.define(:listed, :sources)
    def among(paths) = (paths & listed).reject { sources.excludes?(it) }

    def from_project(path) = (path if among([PercentEscapes.read(path)]).any?)

    NONE = new(listed: [], sources: Sources::DEFAULT)
  end
end
