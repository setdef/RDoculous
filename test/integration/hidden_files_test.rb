# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

# Outside a repository, a hidden file can be private, as .env is.
class HiddenFilesTest < Minitest::Test
  SECRET = "PNG\x00 A secret."

  # Each way to lead to a file, by the file that has it.
  LEADING = {
    "README.md" => "# Shop\n\n[env](.env) ![image](.image.png) <a href=\".raw\">raw</a> <img src=\".keys/raw.png\"> [root](/.rooted)\n",
    "lib/shop.rb" => "# {env}[.commented] and rdoc-image:.shown.png\nmodule Shop\nend\n",
    "Gemfile" => "ENV[.gemfile]\n",
  }.freeze

  HIDDEN = %w[.commented .env .gemfile .image.png .keys/raw.png .raw .rooted .shown.png].freeze

  UNCHECKED = "check-links #false\n"

  def setup = @folder = RDoculous::RealFolder.of(Dir.mktmpdir("rdoculous-hidden-files-test-")).path

  def teardown = FileUtils.rm_rf(@folder)

  def test_puts_no_hidden_file_on_the_site_for_a_link_or_an_image
    build(LEADING.merge(HIDDEN.to_h { [it, SECRET] }), UNCHECKED)

    assert_path_exists File.join(@folder, "tmp/site/trunk/Shop.html")
    assert_empty secrets
  end

  def test_stops_at_each_link_and_image_that_leads_to_a_hidden_file_and_says_why
    status, err = build(LEADING.merge(HIDDEN.to_h { [it, SECRET] }))

    assert_equal 1, status
    assert_equal HIDDEN - %w[.gemfile], err.scan(%r{^rdoculous: trunk/(?:index|Shop)\.html leads to (?:\./)?(\S+), a hidden file, which isn't on the site because no \.document lists it$}).flatten.sort
    refute_path_exists File.join(@folder, "tmp/site/trunk")
  end

  def test_stops_at_a_link_to_a_hidden_file_that_isn_t_there_as_at_any = assert_includes build({ "README.md" => "# Shop\n\n[env](.env)\n" }).last, "rdoculous: trunk/index.html links to ./.env, which leads nowhere\n"

  def test_puts_a_hidden_file_that_a_document_file_lists_on_the_site
    status, = build({ "README.md" => "# Shop\n\n![logo](.github/logo.png) [notes](.github/NOTES.md)\n", ".github/logo.png" => SECRET, ".github/NOTES.md" => "# Notes\n", ".document" => "README.md .github\n" })

    assert_equal [0, %w[.github/logo.png]], [status, secrets.uniq { File.basename(it) }.map { it.partition("/").last }]
  end

  # The hidden files, by the symbolic links that lead to them: for a page, one
  # in a folder that a .document lists, an image, and a file to copy.
  LINKS = { "settings.txt" => ".env", ".github/key.md" => ".keys/key.md", "logo.png" => ".logo.png", "static/leak.bin" => ".static" }.freeze

  def test_puts_no_hidden_file_on_the_site_for_a_symbolic_link_that_leads_to_it
    link(LINKS)
    build({ **LINKS.values.to_h { [it, SECRET] }, "README.md" => "# Shop\n\n![logo](logo.png)\n", "static/fine.txt" => "Fine.\n", ".document" => "*.md *.txt .github\n", ".rdoc_options" => "static_path: [static]\n" }, UNCHECKED)

    assert_path_exists File.join(@folder, "tmp/site/trunk/fine.txt")
    assert_empty secrets
    assert_empty Dir.glob("tmp/site/trunk/**/{settings,key,leak}*", base: @folder)
  end

  def test_puts_the_text_of_a_hidden_file_where_a_page_includes_it_and_not_the_file
    build({ "README.rdoc" => "= Shop\n\n:include: .notice.txt\n", ".notice.txt" => "A notice.\n" })

    assert_includes File.read(File.join(@folder, "tmp/site/trunk/index.html")), "<p>A notice.</p>"
    refute_path_exists File.join(@folder, "tmp/site/trunk/.notice.txt")
  end

  def test_puts_a_hidden_file_that_an_option_or_a_setting_names_on_the_site
    build({ "README.md" => "# Shop\n", ".logo.png" => SECRET, "static/.env" => SECRET, ".site.css" => "p {}\n", ".rdoc_options" => "static_path: [.logo.png, static]\n" }, "style-sheet \".site.css\"\n")

    assert_equal %w[latest/.logo.png trunk/.logo.png], secrets
    assert_path_exists File.join(@folder, "tmp/site/trunk/.site.css")
  end

  PATTERNS = <<~KDL
    section "Named" path="{.github,docs/.named}/**" with-files="yml"
    section "Guides" path="docs" {
      group "Drafts" path="docs/a"
    }
    section "Config" path="config/**" with-files="yml"
    section "Rest" with-files="rb" {
      group "Notes" path=".notes/**"
    }
  KDL

  # The files that each pattern covers, by whether it has their hidden names.
  UNNAMED = %w[.github/.a.md config/prod/.secrets.yml docs/.draft.md docs/a/.b/c.md lib/.c.rb].freeze

  NAMED = %w[.github/a.md .github/ci.yml .notes/a.md docs/.named/a.md].freeze

  def test_gives_a_hidden_file_a_page_only_for_a_pattern_that_has_its_name
    build({ "README.md" => "# Shop\n", "docs/guide.md" => "# Guide\n" }.merge([*UNNAMED, *NAMED].to_h { [it, "# #{it}\n"] }), PATTERNS)

    assert_equal NAMED, [*UNNAMED, *NAMED].select { page?(it) }
    assert_empty UNNAMED.select { |file| texts.any? { it.include?(file) } }
  end

  def test_stops_at_a_link_to_a_hidden_file_that_only_a_folder_s_pattern_covers
    status, err = build({ "README.md" => "# Shop\n\n[draft](docs/.draft.md) [named](.github/a.md)\n", "docs/.draft.md" => "# Draft\n", ".github/a.md" => "# A\n" }, PATTERNS)

    assert_equal 1, status
    assert_equal %w[docs/.draft.md], err.scan(%r{^rdoculous: trunk/index\.html leads to (\S+), a hidden file}).flatten
  end

  def test_gives_a_page_to_each_hidden_file_of_a_repository_that_a_pattern_covers
    repository = Repository.new.write("README.md" => "# Shop\n", "docs/.draft.md" => "# Draft\n", RDoculous::SettingsFile::PATH => PATTERNS).commit

    assert_equal 0, run_in(repository.root).first
    assert_path_exists File.join(repository.root, "tmp/site/trunk/docs/_draft_md.html")
  ensure
    repository&.delete
  end

  # Whoever committed a file chose to show it to everyone who has the repository.
  def test_copies_a_hidden_file_of_a_repository_that_a_link_leads_to
    repository = Repository.new.write("README.md" => "# Shop\n\n[the workflow](.github/ci.yml)\n", ".github/ci.yml" => "on: push\n").commit

    assert_equal 0, run_in(repository.root).first
    assert_equal "on: push\n", File.read(File.join(repository.root, "tmp/site/trunk/.github/ci.yml"))
  ensure
    repository&.delete
  end

  private def build(files, settings = "")
    files.merge(RDoculous::SettingsFile::PATH => settings).each do |path, text|
      file = File.join(@folder, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, text)
    end
    run_in(@folder)
  end

  private def link(links)
    links.each do |name, hidden|
      FileUtils.mkdir_p(File.dirname(File.join(@folder, name)))
      File.symlink(File.join(@folder, hidden), File.join(@folder, name))
    end
  end

  private def run_in(folder)
    err = StringIO.new
    [RDoculous::CommandLine.new(out: StringIO.new, err:, folder:).run(["build"]), err.string]
  end

  private def page?(file) = File.exist?(File.join(@folder, "tmp/site/trunk", "#{file.tr('.', '_')}.html"))

  private def texts = Dir.glob("tmp/site/trunk/**/*.{html,md,txt,js}", base: @folder).map { File.read(File.join(@folder, it)) }

  # The paths on the site of the files that have the secret.
  private def secrets
    site = File.join(@folder, "tmp/site")
    Dir.glob("**/*", File::FNM_DOTMATCH, base: site).select { |path| File.join(site, path).then { File.file?(it) && File.binread(it).include?(SECRET) } }.sort
  end
end
