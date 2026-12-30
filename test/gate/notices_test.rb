# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "yaml"
require_relative "../test_helper"
require_relative "../../tasks/notices/notices"

class NoticesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def setup = @folder = Dir.mktmpdir("rdoculous-notices-test-")

  def teardown = FileUtils.rm_rf(@folder)

  def test_notices_follow_the_cargo_lock_of_each_gem_that_compiles_crates
    expected = Notices::RustGem.app.map(&:heading)
    notices = File.read(File.join(ROOT, Notices::FILE))

    assert_equal expected, notices.lines(chomp: true).grep(/, whose Cargo\.lock has the SHA-256 /), "Run `bundle exec rake notices` to write LICENSE-crates.txt again"
  end

  # Nothing in a gem shows the work whose notice it lacks, so a person reads the
  # gem again when it moves.
  def test_each_notice_of_a_gem_is_for_the_version_that_the_app_has
    gems = Bundler.definition.specs_for([:default]).map { "---- #{it.name} #{it.version}" }
    headings = File.readlines(File.join(ROOT, "LICENSE-gems.txt"), chomp: true).grep(/\A---- /)

    refute_empty headings
    assert_empty headings - gems, "Read what the app's version of the gem contains, then correct LICENSE-gems.txt for it"
  end

  def test_the_notices_cover_every_platform_that_ci_builds_an_app_for
    jobs = YAML.safe_load_file(File.join(ROOT, ".github/workflows/ci.yml")).fetch("jobs")
    platforms = jobs.dig("app", "strategy", "matrix", "include").map { it["platform"] } << jobs.dig("mac-app", "steps").last.dig("with", "name").delete_prefix("app-")

    assert_equal platforms.sort, Notices::TARGETS.keys.sort
  end

  def test_the_app_s_gems_that_compile_crates_are_found_by_their_cargo_lock
    names = Notices::RustGem.app.map(&:name)

    assert_equal %w[commonmarker ferro-kdl ferro-usage_lib selma], names.sort
  end

  def test_a_gem_s_cargo_lock_has_one_sha_256_whatever_its_line_endings
    write(File.join(@folder, "lf", "Cargo.lock"), "version = 4\n")
    write(File.join(@folder, "crlf", "Cargo.lock"), "version = 4\r\n")
    headings = %w[lf crlf].map { Notices::RustGem.new(name: "selma", version: "0.5.4", folder: File.join(@folder, it)).heading }

    assert_equal headings.first, headings.last
  end

  def test_a_gem_s_crates_are_what_its_extension_depends_on_normally_from_crates_io
    metadata = metadata_of(
      root: { deps: [normal("serde"), build("cc"), development("minitest"), normal("magnus")] },
      serde: { deps: [normal("serde_core")] },
      serde_core: {}, cc: {}, minitest: {},
      magnus: { source: nil, deps: [normal("magnus-macros")] },
      "magnus-macros": {},
    )

    assert_equal %w[magnus-macros serde serde_core], Notices::Dependencies.new(metadata).crates.map(&:name).sort
  end

  def test_a_crate_s_license_files_are_those_named_for_a_license_or_a_notice
    crate = crate_with("LICENSE-MIT" => "MIT", "COPYING" => "Unlicense", "NOTICE" => "notice", "README.md" => "read me", "src/lib.rs" => "")

    assert_equal %w[COPYING LICENSE-MIT NOTICE], crate.license_files.map { File.basename(it) }
  end

  def test_a_folder_named_like_a_license_isn_t_a_license_file
    crate = crate_with("LICENSES/MIT.txt" => "MIT", "LICENSE" => "MIT")

    assert_equal %w[LICENSE], crate.license_files.map { File.basename(it) }
  end

  def test_a_crate_s_license_files_include_those_in_its_folders
    crate = crate_with("LICENSE" => "MIT", "src/tables/LICENSE-UNICODE" => "Unicode", "src/lib.rs" => "")

    assert_equal %w[LICENSE src/tables/LICENSE-UNICODE], crate.license_files.map { it.delete_prefix("#{crate.folder}/") }
  end

  def test_a_license_text_in_a_crate_s_folder_isn_t_the_crate_s_own
    error = assert_raises(Notices::Error) { Notices::Texts.new([crate_with({ "third-party/LICENSE-APACHE" => "Apache" }, "usage-lib")], extra_folder).to_h }

    assert_includes error.message, "usage-lib 1.0.0"
  end

  def test_a_text_in_a_crate_s_folder_is_listed_by_its_path_in_the_crate
    texts = Notices::Texts.new([crate_with({ "LICENSE" => "MIT", "src/tables/LICENSE-UNICODE" => "Unicode" }, "regex-syntax")], extra_folder)

    assert_equal({ "MIT\n" => ["regex-syntax 1.0.0: LICENSE"], "Unicode\n" => ["regex-syntax 1.0.0: src/tables/LICENSE-UNICODE"] }, texts.to_h)
  end

  def test_crates_with_the_same_text_share_it
    texts = Notices::Texts.new([crate_with({ "LICENSE" => "same" }, "a"), crate_with({ "LICENSE" => "same" }, "b")], extra_folder)

    assert_equal({ "same\n" => ["a 1.0.0: LICENSE", "b 1.0.0: LICENSE"] }, texts.to_h)
  end

  def test_texts_that_differ_in_their_line_endings_alone_are_one_text_with_lf
    texts = Notices::Texts.new([crate_with({ "LICENSE" => "same\r\ntext" }, "a"), crate_with({ "LICENSE" => "same\ntext\n" }, "b")], extra_folder)

    assert_equal({ "same\ntext\n" => ["a 1.0.0: LICENSE", "b 1.0.0: LICENSE"] }, texts.to_h)
  end

  def test_an_extra_folder_adds_its_files_to_its_crate_s
    crate = crate_with({ "LICENSE" => "MIT" }, "onig_sys")
    write(File.join(extra_folder, "onig_sys-1.0.0", "oniguruma-COPYING"), "BSD")

    assert_equal({ "MIT\n" => ["onig_sys 1.0.0: LICENSE"], "BSD\n" => ["onig_sys 1.0.0: oniguruma-COPYING"] }, Notices::Texts.new([crate], extra_folder).to_h)
  end

  def test_a_crate_without_a_text_stops_the_notices
    error = assert_raises(Notices::Error) { Notices::Texts.new([crate_with({}, "rb-allocator")], extra_folder).to_h }

    assert_includes error.message, "rb-allocator 1.0.0"
  end

  def test_a_crate_with_notices_and_no_license_text_stops_the_notices
    error = assert_raises(Notices::Error) { Notices::Texts.new([crate_with({ "NOTICE.md" => "Usage is under MIT; see LICENSE." }, "usage-lib")], extra_folder).to_h }

    assert_includes error.message, "usage-lib 1.0.0"
  end

  def test_an_extra_folder_for_no_crate_stops_the_notices
    FileUtils.mkdir_p(File.join(extra_folder, "syntect-0.9.0"))

    error = assert_raises(Notices::Error) { Notices::Texts.new([crate_with({ "LICENSE" => "MIT" }, "syntect")], extra_folder).to_h }

    assert_includes error.message, "syntect-0.9.0"
  end

  def test_the_document_lists_each_gem_s_crates_by_their_source_then_the_texts
    crate = crate_with({ "LICENSE" => "The MIT text\n" }, "serde")
    write(File.join(@folder, "selma", "Cargo.lock"), "")
    rust_gem = Notices::RustGem.new(name: "selma", version: "0.5.4", folder: File.join(@folder, "selma"))

    document = Notices::Document.new({ rust_gem => [crate] }, Notices::Texts.new([crate], extra_folder), []).to_s

    assert_includes document, "\n#{rust_gem.heading}\n  serde 1.0.0 (MIT): https://static.crates.io/crates/serde/serde-1.0.0.crate\n"
    assert document.end_with?("\n---- serde 1.0.0: LICENSE\n\nThe MIT text\n")
  end

  def test_a_crate_under_mpl_2_0_ships_its_source_and_one_with_another_choice_doesn_t
    licenses = ["MPL-2.0", "(MIT OR Apache-2.0) AND MPL-2.0", "MIT OR MPL-2.0", "(MIT OR MPL-2.0) AND Unicode-3.0", "MIT"]

    assert_equal [true, true, false, false, false], licenses.map { Notices::Crate.new(name: "c", version: "1.0.0", license: it, folder: @folder).source? }
  end

  def test_a_gem_s_cargo_lock_gives_each_crate_s_sha_256
    write(File.join(@folder, "selma", "Cargo.lock"), <<~TOML)
      version = 4

      [[package]]
      name = "cssparser"
      version = "0.36.0"
      source = "registry+https://github.com/rust-lang/crates.io-index"
      checksum = "#{'a' * 64}"

      [[package]]
      name = "selma"
      version = "0.5.4"
    TOML
    rust_gem = Notices::RustGem.new(name: "selma", version: "0.5.4", folder: File.join(@folder, "selma"))

    assert_equal({ "cssparser 0.36.0" => "a" * 64 }, rust_gem.checksums)
  end

  def test_the_document_says_where_the_app_holds_a_crate_s_source_and_rake_sources_reads_it_back
    crate = crate_with({ "LICENSE" => "The MPL text\n" }, "cssparser")
    source = Notices::Source.of(crate, "b" * 64)

    document = Notices::Document.new({}, Notices::Texts.new([crate], extra_folder), [source]).to_s

    assert_includes document, "\n  build/sources/cssparser-1.0.0.crate, from https://static.crates.io/crates/cssparser/cssparser-1.0.0.crate, SHA-256 #{'b' * 64}\n"
    assert_equal [source], Notices::Source.in(document)
  end

  def test_a_source_is_written_into_its_folder_when_its_sha_256_matches
    bytes = "a crate"
    source = Notices::Source.new(file: "build/sources/cssparser-1.0.0.crate", url: "https://static.crates.io/crates/cssparser/cssparser-1.0.0.crate", sha256: Digest::SHA256.hexdigest(bytes))

    source.write(@folder, { source.url => bytes }.method(:fetch))

    assert_equal bytes, File.binread(File.join(@folder, "build/sources/cssparser-1.0.0.crate"))
  end

  def test_a_source_whose_sha_256_differs_stops_and_writes_nothing
    source = Notices::Source.new(file: "build/sources/cssparser-1.0.0.crate", url: "https://static.crates.io/crates/cssparser/cssparser-1.0.0.crate", sha256: "c" * 64)

    error = assert_raises(Notices::Error) { source.write(@folder, { source.url => "another crate" }.method(:fetch)) }

    assert_includes error.message, source.url
    refute_path_exists File.join(@folder, "build")
  end

  private def extra_folder = File.join(@folder, "extras")

  private def crate_with(files, name = "crate")
    folder = File.join(@folder, "registry", "#{name}-1.0.0")
    FileUtils.mkdir_p(folder)
    files.each { |path, text| write(File.join(folder, path), text) }
    Notices::Crate.new(name:, version: "1.0.0", license: "MIT", folder:)
  end

  private def write(path, text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  private def normal(name) = { "pkg" => name.to_s, "dep_kinds" => [{ "kind" => nil }] }

  private def build(name) = { "pkg" => name.to_s, "dep_kinds" => [{ "kind" => "build" }] }

  private def development(name) = { "pkg" => name.to_s, "dep_kinds" => [{ "kind" => "dev" }] }

  private def metadata_of(**crates)
    registry = "registry+https://github.com/rust-lang/crates.io-index"
    packages = crates.map do |name, crate|
      source = crate.fetch(:source, (registry unless name == :root))
      { "id" => name.to_s, "name" => name.to_s, "version" => "1.0.0", "license" => "MIT", "manifest_path" => File.join(@folder, name.to_s, "Cargo.toml"), "source" => source }
    end
    nodes = crates.map { |name, crate| { "id" => name.to_s, "deps" => crate.fetch(:deps, []) } }
    { "packages" => packages, "workspace_members" => ["root"], "resolve" => { "nodes" => nodes } }
  end
end
