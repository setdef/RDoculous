# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NoCanonicalRoot
    def or(url) = url ? CanonicalRoot.new(url) : self

    def url = nil

    def beneath(_name) = self

    def address(_folder, _page) = nil

    NONE = new.freeze
  end
end
