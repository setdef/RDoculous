# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LookalikeTest < Minitest::Test
  Site = Data.define(:files) do
    def anchors_at(_path) = nil
    def file?(path) = files.include?(path)
  end

  def test_gives_its_page_and_the_text = assert_equal ["Shop.html", "Shop.html: row[i]"], [lookalike.page, lookalike.to_s]

  def test_moves_with_its_page = assert_equal "v1.2/Shop.html: row[i]", lookalike.in(RDoculous::SiteFolder.new(["v1.2"])).to_s

  def test_leads_somewhere_only_when_the_site_has_a_file_at_the_target = assert_equal [true, false], [%w[i], []].map { lookalike.leads_within?(Site.new(it)) }

  # A browser reads the name of a class as a URL with a scheme.
  def test_leads_nowhere_with_the_name_of_a_class = refute lookalike("Shop::Cart").leads_within?(Site.new([]))

  private def lookalike(href = "i") = RDoculous::Lookalike.new(link: RDoculous::Link.new(page: "Shop.html", href:), text: "row[#{href}]")
end
