# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module Unplaced
    def self.listing?(_path) = false

    def self.surroundings = Surroundings::NONE
  end

  module Placement
    def place(part) = @part = part

    def listing?(path) = part.listing?(path)

    def listing_for?(file) = listing?(file.relative_name)

    def surroundings = part.surroundings

    def rdoc_include = IncludePath.new(super, root: FolderPath.new(root.to_s))

    private def part = @part || Unplaced
  end
end
