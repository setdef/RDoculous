# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# The docs of a shop in three versions, which the tests of each theme render.
module ThemedDocs
  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def copies(paths) = files.slice(*paths)
    def hosting = RDoculous::NoHosting::NONE
    def surroundings = RDoculous::Surroundings::NONE
    def rdoc_options = RDoculous::RDocOptions.new("")
    def documented = files
    def publishable = RDoculous::PublishableFiles.new(listed: files.keys, sources: RDoculous::Sources::DEFAULT)
    def supplies = RDoculous::Supplies::NONE
    def summary = nil
    def released? = true
  end

  FILES = {
    "README.md" => "# Shop\n\nThe shop's README.\n",
    "doc/guide.md" => "Read [the start](tour/start.md) first: it has a map.\n\n## The `guide`\n\n### Details\n",
    "doc/tour/start.md" => "# Start here\n",
    "doc/tour/plain.md" => "No heading.\n",
    "doc/tour/rdoc.md" => "# Using [*RDoc*](https://ruby.github.io/rdoc/)\n",
    "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
    "examples/cart/README.md" => "# The cart\n\nRun app.rb.\n",
    "examples/cart/app.rb" => "require \"shop\"\n\n# Prints the cart.\nclass CartApp\n  def run = puts(Shop.cart)\nend\n",
  }.freeze

  TRUNK = Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), FILES)
  NEWEST = Version.new("v1.2.1", RDoculous::SiteFolder.new(["v1.2"]), FILES)
  OLDER = Version.new("v1.1.0", RDoculous::SiteFolder.new(["v1.1"]), FILES)

  SIDEBAR = RDoculous::Sidebar.new(hidden: [], sections: RDoculous::Sections.new(all: [RDoculous::CatchAllSection.new(title: "Pages", file_rules: RDoculous::FileRules.new(listed: RDoculous::FileTypes::RUBY))]))

  PAGES = %w[index.html README_md.html Shop.html doc/guide_md.html doc/tour/start_md.html doc/tour/plain_md.html doc/index.html doc/tour/index.html examples/index.html examples/cart/index.html examples/cart/README_md.html examples/cart/app_rb.html].freeze
end
