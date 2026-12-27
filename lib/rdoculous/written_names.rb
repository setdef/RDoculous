# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class WrittenNames < Data.define(:pattern)
    # Matches each text that a pattern has between slashes, braces, and commas.
    NAME = %r([^/{},]+)

    def all?(names) = (names - pattern.scan(NAME)).empty?
  end
end
