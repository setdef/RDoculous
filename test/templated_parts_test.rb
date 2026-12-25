# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/parsed"

class TemplatedVersionsTest < Minitest::Test
  Version = Data.define(:label, :folder)

  VERSIONS = %w[trunk v3.0 v2.1 v2.0 v1.0].map { Version.new(it, RDoculous::SiteFolder.new([it])) }

  def test_shows_the_first_version_the_latest_and_the_current = assert_equal %w[trunk v3.0 v2.0], versions(current: "v2.0").shown.map(&:label)

  def test_shows_each_version_once_when_the_current_is_the_latest = assert_equal %w[trunk v3.0], versions(current: "v3.0").shown.map(&:label)

  def test_offers_more_when_some_versions_aren_t_shown = assert_predicate versions(current: "v3.0"), :more?

  def test_offers_no_more_when_every_version_is_shown = refute_predicate versions(current: "v3.0", count: 2), :more?

  private def versions(current:, count: 5)
    listed = VERSIONS.first(count)
    RDoculous::Theme::Templated::Versions.new(RDoculous::Switcher.new(versions: listed, latest: listed[1], current: listed.find { it.label == current }))
  end
end

class TemplatedClassIndexTest < Minitest::Test
  def test_lists_the_namespaces_with_their_classes_by_their_last_names = assert_equal(
    '<ul><li><details open><summary><a href="../Teapot.html"><code>Teapot</code></a></summary><ul><li><a href="../Teapot/Cup.html"><code>::Cup</code></a></li><li><a href="../Teapot/Kettle.html" aria-current="page"><code>::Kettle</code></a></li></ul></details></li></ul>',
    index(Parsed.kettle).html.delete("\n")
  )

  def test_opens_the_namespace_of_the_class_being_read = assert index(Parsed.kettle).open?(teapot)

  def test_opens_the_only_namespace_at_the_top_on_every_page = assert index(nil).open?(teapot)

  def test_closes_a_namespace_that_neither_holds_the_class_nor_stands_alone = refute index(nil, grouped: { nil => [teapot, teapot.dup] }).open?(teapot)

  def test_opens_the_namespace_of_the_class_being_read_beside_others_at_the_top = assert index(Parsed.kettle, grouped: { nil => [teapot, teapot.dup] }).open?(teapot)

  def test_lists_nothing_without_classes = refute_includes index(nil, grouped: {}).html, "<li>"

  def test_writes_a_namespace_without_a_page_as_code_without_a_link
    teapot.document_self = false

    assert_includes index(nil).html.delete("\n"), "<summary><code>Teapot</code></summary>"
  end

  def test_leaves_out_a_class_without_a_page_or_classes_in_it
    store.find_class_named("Teapot::Cup").document_self = false

    refute_includes index(nil).html, "Cup"
  end

  def test_names_a_class_at_the_top_by_its_full_name = assert_includes index(nil, grouped: { nil => [store.find_class_named("Teapot::Kettle")] }).html, "<code>Teapot::Kettle</code>"

  private def teapot = @teapot ||= store.find_module_named("Teapot")

  private def store = @store ||= Parsed.store

  private def index(current, grouped: { nil => [teapot], "Teapot" => [store.find_class_named("Teapot::Cup"), store.find_class_named("Teapot::Kettle")] }) = RDoculous::Theme::Templated::ClassIndex.new(grouped:, prefix: "..", current: current&.full_name.to_s)
end
