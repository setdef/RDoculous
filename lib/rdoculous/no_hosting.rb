# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NoHosting
    def file(_path) = nil

    def lines(_excerpt) = nil

    NONE = new.freeze
  end
end
