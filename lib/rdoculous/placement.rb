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

    def self.read(_paths) = {}

    def self.pages_folder = PagesFolder::NONE
  end

  module Placement
    def place(part) = @part = part

    def listing?(path) = part.listing?(path)

    def listing_for?(file) = listing?(file.relative_name)

    def reference_from?(file) = part.reference?(file.relative_name)

    def surroundings = part.surroundings

    def pages_folder = @pages_folder ||= part.pages_folder

    def rdoc_include = IncludePath.new(super, root: StageFolder.new(root.to_s, part))

    private def part = @part || Unplaced
  end
end
