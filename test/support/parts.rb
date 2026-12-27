# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Parts
  Version = Data.define(:all, :surroundings, :documented) do
    def initialize(all: {}, surroundings: RDoculous::Surroundings::NONE, documented: RDoculous::EveryFile) = super

    def label = "v1.0"
    def rdoc_options = RDoculous::RDocOptions.new("")
    def supplies = RDoculous::Supplies::NONE
    def main_page = RDoculous::MainPage::DEFAULT
    def read(paths) = all.slice(*paths)
    def copies(_paths) = {}
    def publishable = RDoculous::PublishableFiles.new(listed: all.keys, sources: RDoculous::Sources::DEFAULT)
    def summary = nil
    def released? = true
  end

  def self.docs(sections: RDoculous::Sections::DEFAULT, **) = RDoculous::Docs.new(version: Version.new(**), files: {}, sections:)

  # The host's addresses of the paths that the repository around gems/cart has.
  Around = Data.define(:paths) do
    def file(path) = Pathname("/gems/cart").join(path).cleanpath.to_s.then { "https://example.com#{it}" if paths.include?(it) }
  end

  def self.gem(*paths, **) = docs(surroundings: RDoculous::Surroundings.new(root: RDoculous::RootPath.new("gems/cart/"), files: Around.new(paths)), **)

  # RDoc chooses no file of these two.
  def self.examples(**) = docs(documented: Set[], sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "examples/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))]), **)

  def self.scripts(*more) = docs(documented: Set[], sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: [".js", *more])))]))
end
