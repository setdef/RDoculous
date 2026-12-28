# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "version_in_memory"

module Parts
  def self.version(files = {}, **) = VersionInMemory.new("v1.0", RDoculous::SiteFolder.new(["v1.0"]), files, **)

  # Its version has the files +all+, and RDoc has chosen +documented+.
  def self.docs(all: {}, documented: RDoculous::EveryFile, sections: RDoculous::Sections::DEFAULT, **) = RDoculous::Docs.new(version: version(all, sources: RDoculous::Sources::DEFAULT.with(sections:), **), documented:)

  # The host's addresses of the paths that the repository around gems/cart has.
  Around = Data.define(:paths) do
    def file(path) = Pathname("/gems/cart").join(path).cleanpath.to_s.then { "https://example.com#{it}" if paths.include?(it) }
  end

  def self.gem(*paths, **) = docs(surroundings: RDoculous::Surroundings.new(root: RDoculous::RootPath.new("gems/cart/"), files: Around.new(paths)), **)

  # RDoc chooses no file of these two.
  def self.examples(**) = docs(documented: Set[], sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "examples/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))]), **)

  def self.scripts(*more) = docs(documented: Set[], sections: RDoculous::Sections.new(all: [RDoculous::Section.new(title: nil, pattern: RDoculous::PathPattern.new(text: "demos/**"), file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes.new(extensions: [".js", *more])))]))
end
