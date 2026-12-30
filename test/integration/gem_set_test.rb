# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/gem_repository"

class GemSetTest < Minitest::Test
  def teardown = @repository&.delete

  def test_adds_up_what_a_file_can_repeat_and_takes_the_gem_s_of_any_other_setting
    settings = member(<<~SHARED, <<~OWN).settings
      gems "gems/*" {
        exclude "docs/contributors"
        hide "docs/old"
        section "Shared" path="docs/**"
        versions "major"
        oldest-version "1.0.0"
      }
    SHARED
      exclude "bin"
      hide "docs/new"
      section "Own" path="docs/how-to/**"
      versions "patch"
    OWN

    assert_equal [%w[bin docs/contributors], %w[docs/new docs/old], %w[Own Shared]], [settings.excluded.map(&:text), settings.sidebar.hidden.map(&:text), settings.sidebar.sections.all.map(&:title)]
    assert_equal [RDoculous::Lineup::NAMED.fetch("patch"), "1.0.0"], [settings.releases.lineup, settings.releases.oldest_version.version.to_s]
  end

  def test_takes_a_theme_and_files_from_the_gem_then_the_block_then_the_set
    write(%(theme "folio"\nstyle-sheet "set.css"\nversion-index "set.erb"\ngems "gems/*" {\n  style-sheet "block.css"\n  version-index "block.erb"\n}\n), %(version-index "own.erb"\n))
    @repository.write("set.css" => "set", "set.erb" => "set", "gems/cart/block.css" => "block", "gems/cart/block.erb" => "block", "gems/cart/own.erb" => "own").commit
    settings = set.checked.members.all.first.settings

    assert_equal [RDoculous::Theme::Folio, "own"], [settings.appearance.theme, settings.appearance.index_template.render({})]
    Dir.mktmpdir { |folder| assert_equal(%w[block], settings.appearance.style(folder).sheets.map { File.read(it) }) }
  end

  def test_reads_the_files_of_the_set_from_its_root
    write(%(style-sheet "docs/set.css"\nversion-index "docs/set.erb"\ngem-index "docs/list.erb"\ngems "gems/*"\n))
    @repository.write("docs/set.css" => "set", "docs/set.erb" => "of the set", "docs/list.erb" => "a list").commit
    settings = set.checked.members.all.first.settings

    assert_equal ["of the set", "a list"], [settings.appearance.index_template, set.outside.list_template].map { it.render({}) }
    Dir.mktmpdir { |folder| assert_equal(%w[set], settings.appearance.style(folder).sheets.map { File.read(it) }) }
  end

  def test_doesn_t_give_a_gem_the_name_of_the_set = assert_equal "cart", member(%(name "Shop"\ngems "gems/*"\n)).name

  def test_names_a_gem_by_its_settings_or_its_rdoc_options_or_its_folder
    write(%(gems "gems/*"\n), %(name "shop-cart"\n))
    @repository.gem("gems/api", "").gem("gems/old", "").gem("gems/wrong", "").write("gems/api/.rdoc_options" => "title: Shop API\n", "gems/wrong/.rdoc_options" => "title: [\n").commit

    assert_equal ["Shop API", "shop-cart", "old", "wrong"], set.members.all.map(&:name)
  end

  def test_puts_a_gem_s_canonical_site_in_its_folder_of_the_set_s = assert_equal "https://example.com/docs/cart/index.html", address(%(canonical-root "https://example.com/docs"\ngems "gems/*"\n))

  def test_keeps_a_canonical_site_of_the_gem_s = assert_equal "https://cart.example.com/index.html", address(%(canonical-root "https://example.com/docs"\ngems "gems/*"\n), %(canonical-root "https://cart.example.com/"\n))

  def test_gives_no_canonical_address_without_a_setting = assert_nil address(%(gems "gems/*"\n))

  def test_takes_folders_that_the_patterns_cover_and_says_why_it_leaves_out_others
    write(%(gems "gems/*" "tool" "gems/{cart,none}"\n))
    @repository.gem("tool", "").gem("other/api", "").write("gems/bare/README.md" => "", "gems/NOTES.md" => "", "gems/cart/examples/app/#{GemRepository::SETTINGS}" => "", "gems/theirs/.git" => "", "gems/theirs/#{GemRepository::SETTINGS}" => "")
    File.symlink("../other/api", File.join(@repository.root, "gems/link"))
    said = StringIO.new
    RDoculous::GemSet::Announcement.new(folders: set.folders).to(RDoculous::Console.new(out: said, err: said))

    assert_equal %w[gems/cart tool], set.members.all.map { it.written.folder.path }
    assert_equal(
      ["gems/bare, which has no settings file", "gems/link, which a symbolic link leads to", "gems/theirs, which is in another Git repository"].map { "rdoculous: leaving out #{it}" } << "rdoculous: reading the gems, 2 in all",
      said.string.lines(chomp: true)
    )
  end

  def test_finds_the_mistakes_of_every_file_at_once
    write(%(tags "v*"\ngems "gems/*"\n), %(gems "x"\n))
    @repository.gem("gems/api", "nope 1\n").gem("gems/broken", "{{\n").commit

    assert_equal(
      [".config/rdoculous/config.kdl:1: tags is about", "gems/api/.config/rdoculous/config.kdl:1: RDoculous has no", "gems/broken/.config/rdoculous/config.kdl isn't KDL", "gems/cart/.config/rdoculous/config.kdl:1: gems is about"],
      complaints.map { it[/\A\S+ \S+ \S+( \S+)?/] }.then { |lines| lines.grep(/tags|has no|isn't|gems is/) }
    )
  end

  def test_finds_what_two_files_have_together_beside_what_each_has_alone
    write(%(canonical-root "docs/"\ngems "gems/*" {\n  style-sheet "nope.css"\n  root "trunk"\n}\nversion-index "nope.erb"\n), %(oldest-version "abc"\nversions "latest"\n))
    @repository.gem("gems/api", "nope 1\nversions \"latest\"\n").commit

    assert_equal(
      [".:6: version-index", ".:1: canonical-root", "gems/api:1: RDoculous", "gems/cart:1: oldest-version", ".:3: style-sheet", ".:4: root"],
      complaints.map { it.sub("/.config/rdoculous/config.kdl", "").sub(".config/rdoculous/config.kdl", ".")[/\A\S+ \S+/] }
    )
  end

  def test_finds_a_file_of_the_block_that_a_gem_lacks_unless_the_gem_gives_another
    write(%(gems "gems/*" {\n  style-sheet "a.css"\n}\n))
    @repository.gem("gems/api", %(style-sheet "b.css"\n)).write("gems/api/b.css" => "").commit

    assert_equal [".config/rdoculous/config.kdl:2: style-sheet takes the path of a plain file in the commit that HEAD points to, and a.css isn't one in gems/cart"], complaints
  end

  def test_finds_settings_of_a_gem_that_contradict_those_of_the_block
    write(%(gems "gems/*" {\n  root "trunk"\n}\n), %(// Ours\nversions "latest"\n))
    versions = complaints
    @repository.write(GemRepository::SETTINGS => %(gems "gems/*" {\n  versions "latest"\n}\n), "gems/cart/#{GemRepository::SETTINGS}" => %(// Ours\nroot "trunk"\n))

    assert_equal([1, 1], [versions, complaints].map(&:size))
    assert_equal [".config/rdoculous/config.kdl:2: root trunk puts trunk's docs", "gems/cart/.config/rdoculous/config.kdl:2: root trunk puts trunk's docs"], [versions, complaints].flatten.map { it[/\A.*trunk's docs/] }
    [versions, complaints].flatten.each { assert_operator it, :end_with?, " in gems/cart" }
  end

  def test_finds_two_gems_with_one_name
    write(%(name "Shop"\ngems "gems/*" "libs/*"\n))
    @repository.gem("libs/cart", "").commit

    assert_equal [".config/rdoculous/config.kdl:2: gems/cart and libs/cart have one name, and the sites of a set are in folders of their gems' names"], complaints
  end

  def test_is_around_the_folders_that_its_patterns_cover
    write(%(gems "gems/*"\n))
    @repository.gem("tool", "").commit

    assert_equal([@repository.root, nil, nil], %w[gems/cart tool .].map { around(it)&.set&.root })
  end

  def test_isn_t_around_a_folder_below_a_file_without_gems
    write(%(name "Shop"\n))

    assert_nil around("gems/cart")
  end

  def test_stops_at_a_settings_file_that_isn_t_kdl_above_the_set_too
    write("{{\n")
    @repository.gem("shop", %(gems "gems/*"\n)).gem("shop/gems/api", "").commit

    assert_match(%r{\A\.\./\.\./\.\./\.config/rdoculous/config\.kdl isn't KDL}, assert_raises(RDoculous::Error) { around("shop/gems/api") }.message)
  end

  def test_is_around_the_folders_of_every_gems_setting_so_that_a_second_one_stops_the_build
    write(%(gems "gems/*"\ngems "libs/*"\n))
    @repository.gem("libs/api", "").commit

    assert_equal([@repository.root] * 2, %w[gems/cart libs/api].map { around(it)&.set&.root })
    assert_match(/:2: gems is given 2 times/, complaints.first)
  end

  def test_isn_t_around_a_folder_outside_a_repository = Dir.mktmpdir do |folder|
    FileUtils.mkdir_p(File.join(folder, "gems/cart/.config/rdoculous"))
    FileUtils.mkdir_p(File.join(folder, ".config/rdoculous"))
    File.write(File.join(folder, GemRepository::SETTINGS), %(gems "gems/*"\n))

    assert_nil RDoculous::GemSet::Search.new(checkout: RDoculous::Checkout.at(File.join(folder, "gems/cart"), output: "doc")).nearest
  end

  private def write(shared, own = "") = @repository = GemRepository.of(shared, cart: own)

  private def set = RDoculous::Checkout.at(@repository.root, output: "doc").then { RDoculous::GemSet::Candidate.new(checkout: it, file: RDoculous::SettingsFile.in(it)).set }

  private def member(shared, own = "") = write(shared, own).then { set.checked.members.all.first }

  private def address(shared, own = "") = member(shared, own).settings.canonical_root.address(RDoculous::SiteFolder::ROOT, "index.html")

  private def complaints = set.then { RDoculous::GemSet::Complaints.new(set: it, members: it.members).to_a }

  private def around(folder) = RDoculous::GemSet::Search.new(checkout: RDoculous::Checkout.at(File.join(@repository.root, folder), output: "doc")).nearest
end
