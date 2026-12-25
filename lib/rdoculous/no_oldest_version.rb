# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NoOldestVersion
    def admits?(_tag) = true

    NONE = new.freeze
  end
end
