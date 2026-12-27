# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module HiddenFiles
    def self.include?(path) = path.split("/").any? { it.start_with?(".") }
  end
end
