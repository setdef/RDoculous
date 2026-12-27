# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FileRules < Data.define(:listed)
    def initialize(listed: FileTypes::NONE) = super

    DEFAULT = new

    def lists?(path) = listed.include?(path)
  end
end
