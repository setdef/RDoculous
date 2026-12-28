# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module Unplaced
    def self.listing?(_path) = false

    def self.reference?(_path) = true

    def self.surroundings = Surroundings::NONE

    def self.publishable = PublishableFiles::NONE

    def self.excluded = []

    def self.choose(files, _options) = files
  end

  module Placement
    def place(part) = @part = part

    def part = @part || Unplaced

    def listing_for?(file) = part.listing?(file.relative_name)

    def reference_from?(file) = part.reference?(file.relative_name)
  end
end
