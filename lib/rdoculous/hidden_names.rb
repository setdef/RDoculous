# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class HiddenNames < Data.define(:names)
    HIDDEN = /\A\./

    def self.of(path) = new(path.to_s.split("/").grep(HIDDEN))

    def self.places(path) = Pathname(path).ascend.select { of(it) == of(path) }

    def any? = names.any?
  end
end
