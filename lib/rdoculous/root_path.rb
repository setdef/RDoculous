# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RootPath < Data.define(:prefix)
    # Matches the folders above that a path starts with.
    ABOVE = %r{\A(?:\.\.(?:/|\z))*}

    def to(path) = path.start_with?(prefix) ? path.delete_prefix(prefix) : "#{climb}#{path}"

    def in_repository?(path) = climb.start_with?(path[ABOVE].to_s)

    private def climb = "../" * prefix.count("/")
  end
end
