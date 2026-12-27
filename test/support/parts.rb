# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Parts
  Version = Data.define(:surroundings) do
    def initialize(surroundings: RDoculous::Surroundings::NONE) = super

    def label = "v1.0"
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(_paths) = {}
    def summary = nil
    def released? = true
  end

  def self.docs(sections: RDoculous::Sections::DEFAULT, **) = RDoculous::Docs.new(version: Version.new(**), files: {}, sections:)

  def self.examples = docs(sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "examples/**"), file_types: RDoculous::FileTypes::RUBY)]))

  def self.scripts = docs(sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_types: RDoculous::FileTypes.new(extensions: %w[.js]))]))
end
