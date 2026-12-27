# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Surroundings < Data.define(:prefix)
    NONE = new(prefix: "")

    def from_project(path) = path.start_with?(prefix) ? path.delete_prefix(prefix) : "#{climb}#{path}"

    private def climb = "../" * prefix.count("/")
  end
end
