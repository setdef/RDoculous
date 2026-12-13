# frozen_string_literal: true

require_relative "test_helper"

class FileLinkTest < Minitest::Test
  def test_leads_to_a_file_beside_the_page = assert_equal "doc/chart.png", file("chart.png")

  def test_leads_to_a_file_in_a_folder_above_the_page = assert_equal "doc/images/chart.png", file("../../doc/images/chart.png", page: "examples/cart/README_md.html")

  def test_leads_to_a_file_from_the_main_page = assert_equal "LICENSE.txt", file("./LICENSE.txt", page: "README_md.html")

  def test_leaves_out_the_fragment_and_the_query = assert_equal "doc/data.csv", file("data.csv?raw=1#row-2")

  def test_reads_the_escapes_of_a_url = assert_equal "doc/my chart é.png", file("my%20chart%20%C3%A9.png")

  def test_leads_to_no_file_outside_the_version = assert_nil file("../../secret.txt")

  def test_leads_to_no_file_on_the_web = %w[https://example.com/chart.png mailto:shop@example.com rdoc-ref:Shop link:https://example.com/a.png].each { assert_nil file(it), it }

  def test_leads_to_no_file_from_the_server_s_root = assert_nil file("/chart.png")

  def test_leads_to_no_file_from_a_place_on_the_page = assert_nil file("#install")

  def test_leads_to_no_file_where_rdoc_sends_a_link_to_ruby_rdoc_or_markdown_to_a_page = %w[app.rb guide.rdoc tour.MD start.md#install].each { assert_nil file(it), it }

  def test_leads_to_a_file_of_another_kind_itself = assert_equal "doc/app.rbs", file("app.rbs")

  def test_leads_to_no_file_where_a_link_to_a_signature_in_sig_leads_to_the_reference = assert_nil file("../sig/shop/cart.rbs")

  def test_leads_to_a_ruby_file_in_lib_as_source = assert_equal "lib/shop/cart.rb", source("../lib/shop/cart.rb#L3")

  def test_leads_to_a_signature_in_sig_as_source = assert_equal "sig/shop/cart.rbs", source("../sig/shop/cart.rbs")

  def test_leads_to_no_source_elsewhere = %w[app.rb ../examples/app.rb ../lib/shop/data.json ../sig/shop/cart.rb ../lib/cart.rbs https://example.com/lib/shop.rb ../../lib/shop.rb].each { assert_nil source(it), it }

  def test_leads_into_the_version_to_any_file = assert_equal %w[demos/app.js doc/guide.md lib/shop/cart.rb], %w[../demos/app.js?plain=1#top guide.md ../lib/shop/cart.rb].map { link(it).in_version }

  def test_leads_into_the_version_nowhere_off_it = %w[https://example.com/demos/app.js /demos/app.js #top ../../app.js].each { assert_nil link(it).in_version, it }

  def test_leads_to_a_path_in_the_version_from_the_page_keeping_the_query_and_fragment = assert_equal "../demos/app_js.html?plain=1#top", link("../demos/app.js?plain=1#top").with_rest("demos/app_js.html")

  def test_leads_to_a_path_from_a_page_in_another_folder = assert_equal "../../demos/app_js.html", link("../../demos/app.js", page: "doc/guides/start_md.html").with_rest("demos/app_js.html")

  private def link(url, page: "doc/guide_md.html") = RDoculous::FileLink.new(url:, page:)

  private def file(url, page: "doc/guide_md.html") = RDoculous::FileLink.new(url:, page:).file

  private def source(url) = RDoculous::FileLink.new(url:, page: "doc/guide_md.html").source
end
