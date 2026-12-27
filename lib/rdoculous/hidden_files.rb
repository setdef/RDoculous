# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module HiddenFiles
    def self.include?(path) = HiddenNames.of(path).any?
  end
end
