# frozen_string_literal: true

require "stringio"
require_relative "test_helper"
require_relative "support/shop"

class SiteTest < Minitest::Test
  def self.build_into(output, project: RDoculous::Project.of(RDoculous::Checkout.at(Shop.repository.root, output: nil)), built_sites: RDoculous::BuiltSites.in(TEST_STATE))
    err = StringIO.new
    RDoculous::Site.new(project:, output:, err:, built_sites:).build
    [output, err.string]
  end

  def teardown = FileUtils.rm_rf(@parent.to_s)

  Failing = Data.define(:root) do
    def name = "Broken"
    def versions = raise(RDoculous::Error, "git ls-tree failed")
    def latest = nil
    def style(_folder) = RDoculous::Theme::Style::DEFAULT
  end

  def test_has_trunk_the_highest_release_of_each_minor_version_latest_and_the_libraries = assert_equal %w[index.html latest libraries trunk v1.1 v1.2 v1.3], Dir.children(output).sort

  def test_leaves_out_the_record_rdoc_keeps_of_when_it_wrote_a_folder = assert_empty Dir.glob("**/created.rid", base: output)

  def test_serves_the_libraries_that_the_pages_scripts_load = assert_path_exists File.join(output, "libraries", "mermaid", "mermaid.esm.min.mjs")

  def test_links_its_index_to_each_version_newest_first_marking_the_latest = assert_equal(
    [%w[trunk/index.html trunk], %w[v1.3/index.html v1.3.0-rc.1], ["v1.2/index.html", "v1.2.1 (latest)"], %w[v1.1/index.html v1.1.0]],
    read("index.html").scan(%r{<a href="([^"]+)">([^<]+)</a>})
  )

  def test_lists_every_version_in_the_switcher_of_every_page_marking_the_latest = %w[trunk v1.3 v1.2 v1.1].each do |folder|
    pages = Dir.glob("#{folder}/**/*.html", base: output)

    refute_empty pages
    pages.each do |page|
      switcher = read(page)[%r{<nav class="rdoculous-versions".*?</nav>}m].to_s

      assert_equal ["trunk", "v1.3.0-rc.1", "v1.2.1 (latest)", "v1.1.0"], switcher.scan(%r{<a href="[^"]+" aria-current="\w+">([^<]+)</a>}).flatten, page
    end
  end

  def test_shows_each_page_s_version_in_its_switcher = { "trunk" => "trunk", "v1.2" => "v1.2.1", "v1.1" => "v1.1.0" }.each do |folder, name|
    assert_includes read("#{folder}/doc/guide_md.html"), "<summary>#{name}</summary>"
  end

  def test_links_the_style_sheets_of_the_latest_release_s_pages_from_its_index_in_the_same_order = begin
    page = read("v1.2/doc/guide_md.html")

    assert_equal %w[v1.2/css/rdoc.css v1.2/rdoculous.css], stylesheets(read("index.html"))
    assert_equal stylesheets(page), stylesheets(read("index.html")).map { it.delete_prefix("v1.2/") }
    stylesheets(read("index.html")).each { assert_path_exists File.join(output, it) }
  end

  def test_leads_latest_to_the_docs_of_the_newest_release = %w[index.html doc/guide_md.html examples/cart/app_rb.html].each do |page|
    assert_equal read("v1.2/#{page}").sub(%r{<nav class="rdoculous-versions".*?</nav>}m, ""), read("latest/#{page}").sub(%r{<nav class="rdoculous-versions".*?</nav>}m, ""), page
    assert_includes read("latest/#{page}"), "Release 1.2.1." if page == "index.html"
  end

  def test_shows_the_newest_release_as_the_current_version_on_the_pages_of_latest = assert_includes read("latest/doc/guide_md.html"), "<summary>v1.2.1</summary>"

  def test_treats_trunk_as_the_latest_version_before_the_first_release = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Cart\n\nOn trunk.\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))
    index = File.read(File.join(public, "index.html"))

    assert_equal File.read(File.join(public, "trunk", "index.html")), File.read(File.join(public, "latest", "index.html"))
    assert_equal [["trunk/index.html", "trunk (latest)"]], index.scan(%r{<a href="([^"]+)">([^<]+)</a>})
    assert_equal %w[trunk/css/rdoc.css trunk/rdoculous.css], stylesheets(index)
  ensure
    repository&.delete
  end

  def test_marks_the_body_of_its_index_so_that_a_style_sheet_can_single_it_out = assert_includes read("index.html"), '<body class="rdoculous-front-page">'

  def test_names_the_project_on_its_index = assert_includes read("index.html"), "<title>#{project_name} documentation</title>"

  def test_names_the_project_and_the_version_on_every_page = { "trunk" => "trunk", "v1.2" => "v1.2.1", "v1.1" => "v1.1.0" }.each do |folder, label|
    pages = Dir.glob("#{folder}/**/*.html", base: output)

    refute_empty pages
    pages.each { assert_includes read(it), "#{project_name} #{label}", it }
  end

  def test_builds_trunk_from_the_commit_head_names = assert_includes read("trunk/index.html"), "Release 1.3.0, a preview."

  def test_builds_no_trunk_page_of_a_change_the_checkout_holds_uncommitted
    refute_includes read("trunk/index.html"), "On trunk, with an uncommitted change."
    assert_path_exists File.join(output, "trunk", "doc", "old_md.html")
  end

  def test_builds_no_trunk_page_of_a_file_git_doesn_t_track = refute_path_exists File.join(output, "trunk", "doc", "new_md.html")

  def test_builds_a_release_from_its_tag = assert_includes read("v1.2/index.html"), "Release 1.2.1."

  def test_builds_a_minor_version_without_a_release_from_its_highest_prerelease = assert_includes read("v1.3/index.html"), "Release 1.3.0, a preview."

  def test_writes_the_latest_release_s_docs_in_latest_when_a_prerelease_has_its_minor_version_s_folder = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Cart\n\nRelease 1.5.0.\n").commit(tag: "v1.5.0")
    repository.write("README.md" => "# Cart\n\nRelease 1.5.1.rc1.\n").commit(tag: "v1.5.1.rc1")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))
    prerelease = File.read(File.join(public, "v1.5", "index.html"))
    latest = File.read(File.join(public, "latest", "index.html"))

    assert_includes prerelease, "Release 1.5.1.rc1."
    assert_includes latest, "Release 1.5.0."
    assert_includes latest, "<summary>v1.5.0</summary>"
    assert_includes prerelease, '<a href="../latest/index.html" aria-current="false">v1.5.0 (latest)</a>'
    assert_equal [%w[trunk/index.html trunk], %w[v1.5/index.html v1.5.1.rc1], ["latest/index.html", "v1.5.0 (latest)"]], File.read(File.join(public, "index.html")).scan(%r{<a href="([^"]+)">([^<]+)</a>})
  ensure
    repository&.delete
  end

  def test_writes_the_latest_release_s_docs_at_the_root_with_root_latest_when_a_prerelease_has_its_minor_version_s_folder = in_folder do |public|
    repository = Repository.new.write(".config/rdoculous/config.kdl" => "root latest\n", "README.md" => "# Cart\n\nRelease 1.5.0.\n").commit(tag: "v1.5.0")
    repository.write("README.md" => "# Cart\n\nRelease 1.5.1.rc1.\n").commit(tag: "v1.5.1.rc1")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_includes File.read(File.join(public, "index.html")), "Release 1.5.0."
    assert_includes File.read(File.join(public, "v1.5", "index.html")), '<a href="../index.html" aria-current="false">v1.5.0 (latest)</a>'
    assert_equal %w[css index.html js libraries trunk v1.5], Dir.children(public).sort & %w[css index.html js latest libraries trunk v1.5]
  ensure
    repository&.delete
  end

  def test_has_a_folder_for_each_major_version_with_versions_major = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Cart\n\nRelease 1.0.0.\n").commit(tag: "v1.0.0")
    repository.write(RDoculous::SettingsFile::PATH => "versions major\n", "README.md" => "# Cart\n\nRelease 1.1.0.\n").commit(tag: "v1.1.0")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_equal %w[index.html latest libraries trunk v1], Dir.children(public).sort
    assert_includes File.read(File.join(public, "v1", "index.html")), "Release 1.1.0."
    assert_equal [%w[trunk/index.html trunk], ["v1/index.html", "v1.1.0 (latest)"]], File.read(File.join(public, "index.html")).scan(%r{<a href="([^"]+)">([^<]+)</a>})
  ensure
    repository&.delete
  end

  def test_has_trunk_and_the_latest_release_in_latest_with_versions_latest_and_trunk = in_folder do |public|
    repository = Repository.new.write(RDoculous::SettingsFile::PATH => "versions latest-and-trunk\n", "README.md" => "# Cart\n\nRelease 1.0.0.\n").commit(tag: "v1.0.0")
    repository.write("README.md" => "# Cart\n\nRelease 1.1.0.\n").commit(tag: "v1.1.0")
    repository.write("README.md" => "# Cart\n\nRelease 1.2.0.rc1.\n").commit(tag: "v1.2.0.rc1")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_equal %w[index.html latest libraries trunk], Dir.children(public).sort
    assert_includes File.read(File.join(public, "latest", "index.html")), "Release 1.1.0."
    assert_includes File.read(File.join(public, "trunk", "index.html")), '<a href="../latest/index.html" aria-current="false">v1.1.0 (latest)</a>'
    assert_equal [%w[trunk/index.html trunk], ["latest/index.html", "v1.1.0 (latest)"]], File.read(File.join(public, "index.html")).scan(%r{<a href="([^"]+)">([^<]+)</a>})
  ensure
    repository&.delete
  end

  def test_puts_the_latest_release_at_the_root_with_versions_latest_and_trunk_and_root_latest = in_folder do |public|
    repository = Repository.new.write(RDoculous::SettingsFile::PATH => "versions latest-and-trunk\nroot latest\n", "README.md" => "# Cart\n\nRelease 1.0.0.\n").commit(tag: "v1.0.0")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_includes File.read(File.join(public, "index.html")), "Release 1.0.0."
    assert_includes File.read(File.join(public, "trunk", "index.html")), '<a href="../index.html" aria-current="false">v1.0.0 (latest)</a>'
    assert_empty Dir.children(public) & %w[latest v1.0]
  ensure
    repository&.delete
  end

  def test_has_trunk_alone_in_trunk_and_latest_with_versions_trunk = in_folder do |public|
    repository = Repository.new.write(RDoculous::SettingsFile::PATH => "versions trunk\n", "README.md" => "# Cart\n\nRelease 1.0.0.\n").commit(tag: "v1.0.0")
    repository.write("README.md" => "# Cart\n\nOn trunk.\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_equal %w[index.html latest libraries trunk], Dir.children(public).sort
    assert_equal File.read(File.join(public, "trunk", "index.html")), File.read(File.join(public, "latest", "index.html"))
    refute_includes File.read(File.join(public, "trunk", "index.html")), "rdoculous-versions"
    assert_equal [["trunk/index.html", "trunk (latest)"]], File.read(File.join(public, "index.html")).scan(%r{<a href="([^"]+)">([^<]+)</a>})
  ensure
    repository&.delete
  end

  def test_has_the_latest_release_alone_in_latest_with_versions_latest = in_folder do |public|
    repository = Repository.new.write(RDoculous::SettingsFile::PATH => "versions latest\n", "README.md" => "# Cart\n\nRelease 1.0.0.\n").commit(tag: "v1.0.0")
    repository.write("README.md" => "# Cart\n\nOn trunk.\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_equal %w[index.html latest libraries], Dir.children(public).sort
    assert_includes File.read(File.join(public, "latest", "index.html")), "Release 1.0.0."
    refute_includes File.read(File.join(public, "latest", "index.html")), "rdoculous-versions"
    assert_equal [["latest/index.html", "v1.0.0 (latest)"]], File.read(File.join(public, "index.html")).scan(%r{<a href="([^"]+)">([^<]+)</a>})
  ensure
    repository&.delete
  end

  def test_puts_the_latest_release_alone_at_the_root_with_versions_latest_and_root_latest = in_folder do |public|
    repository = Repository.new.write(RDoculous::SettingsFile::PATH => "versions latest\nroot latest\n", "README.md" => "# Cart\n\nRelease 1.0.0.\n").commit(tag: "v1.0.0")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_includes File.read(File.join(public, "index.html")), "Release 1.0.0."
    assert_empty Dir.children(public) & %w[latest trunk v1.0]
  ensure
    repository&.delete
  end

  def test_makes_a_page_of_each_example_in_each_version = %w[trunk v1.2 v1.1].each do |folder|
    assert_includes read("#{folder}/examples/README_md.html"), "<h1 id=\"user-content-examples\">"
    assert_includes read("#{folder}/examples/cart/app_rb.html"), "<p>Prints the cart.</p>"
  end

  def test_reads_the_signatures_in_sig_examples_into_the_reference = %w[trunk v1.2 v1.1].each do |folder|
    assert_path_exists File.join(output, folder, "CartApp.html")
    assert_includes read("#{folder}/index.html"), '<a href="./CartApp.html">CartApp</a>'
  end

  def test_publishes_the_image_a_guide_shows_in_each_version = %w[trunk v1.2 v1.1].each do |folder|
    assert_includes read("#{folder}/doc/guide_md.html"), '<img src="images/cart.png" alt="cart" />'
    assert_equal "A picture of the cart.\n", read("#{folder}/doc/images/cart.png")
  end

  def test_shows_an_example_s_image_linked_to_the_example_s_page = %w[trunk v1.2 v1.1].each do |folder|
    assert_includes read("#{folder}/examples/README_md.html"), '<a href="cart/app_rb.html"><img src="../doc/images/cart.png" alt="The cart" /></a>'
    assert_path_exists File.join(output, folder, "examples", "cart/app_rb.html")
    assert_path_exists File.join(output, folder, "examples", "../doc/images/cart.png")
  end

  # Reads every finished page, the templates' too, which the build's own check doesn't.
  def test_leads_every_link_of_every_page_of_every_version_somewhere
    notes = RDoculous::PageNotes.new
    Dir.glob("**/*.html", base: output).each { notes.html(it, File.read(File.join(output, it))) }

    assert_empty RDoculous::Pages.new(output, [notes]).broken_links
  end

  def test_leaves_out_a_file_no_page_shows = refute_path_exists File.join(output, "trunk/doc/images/unused.png")

  def test_sends_a_link_to_the_readme_to_the_main_page = assert_includes read("v1.1/doc/guide_md.html"), 'href="../index.html#user-content-shop"'

  Version = Data.define(:label, :folder, :files) do
    def main_page = RDoculous::MainPage::DEFAULT
    def semver = nil
    def gem_version = nil
    def copies(paths) = files.slice(*paths)
  end

  Project = Data.define(:name, :versions) do
    def latest = versions.first
    def latest_folder = RDoculous::LatestFolder::FOLDER
    def check_links? = false
    def style(_folder) = RDoculous::Theme::Style::DEFAULT
    def sidebar = RDoculous::Sidebar::DEFAULT
    def front_pages(look) = [RDoculous::Index.of(look, RDoculous::IndexTemplate::DEFAULT)]
  end

  # A project whose settings put trunk's docs at the site's root, in place
  # of the front page.
  class RootedProject < Project
    def front_pages(_look) = []
  end

  # A project whose settings put the latest version's docs at the site's
  # root, in place of the front page and of latest/.
  class LatestRootedProject < RootedProject
    def latest = versions.last
    def latest_folder = RDoculous::SiteFolder::ROOT
  end

  # A version that notes what the output folder's parent holds while the
  # site builds.
  Peeking = Data.define(:parent, :seen) do
    def label = "trunk"
    def folder = RDoculous::SiteFolder.new(["trunk"])
    def main_page = RDoculous::MainPage::DEFAULT
    def semver = nil
    def gem_version = nil
    def files = {}.tap { seen.concat(Dir.children(parent)) }
    def copies(_paths) = {}
  end

  def test_says_what_it_builds = in_folder do |public|
    versions = [Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), { "README.md" => "# Cart\n" }), Version.new("v0.1.0", RDoculous::SiteFolder.new(["v0.1"]), {})]
    _, err = SiteTest.build_into(public, project: Project.new("Cart", versions))

    assert_equal "rdoculous: building trunk\nrdoculous: building v0.1.0\nrdoculous: wrote the site to #{public}\n", err
  end

  def test_says_on_the_same_stream_which_file_of_which_version_it_leaves_out = in_folder do |public|
    versions = [Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), { "README.md" => "# Cart\n", "sig/cart.rbs" => "class Cart\n  def total: (\nend\n" }), Version.new("v0.1.0", RDoculous::SiteFolder.new(["v0.1"]), {})]
    output, err = SiteTest.build_into(public, project: Project.new("Cart", versions))

    assert_match(%r{\Ardoculous: building trunk\nrdoculous: trunk: leaving out sig/cart\.rbs, which RDoc can't parse: .*\nrdoculous: building v0\.1\.0\n}, err)
    assert_path_exists File.join(output, "trunk", "index.html")
  end

  def test_lets_others_read_the_site_as_they_can_a_new_folder = in_folder do |public|
    SiteTest.build_into(public, project: cart)
    Dir.mkdir(File.join(File.dirname(public), "new"))

    assert_equal File.stat(File.join(File.dirname(public), "new")).mode, File.stat(public).mode
  end

  def test_builds_in_a_hidden_folder_beside_the_output_folder = in_folder do |public|
    peeking = Peeking.new(File.dirname(public), [])
    SiteTest.build_into(public, project: Project.new("Cart", [peeking]))

    assert_equal 1, peeking.seen.size
    assert_match(/\A\.rdoculous-/, peeking.seen.first)
  end

  def test_records_the_folder_as_one_it_built_outside_it = in_folder do |public|
    SiteTest.build_into(public, project: cart, built_sites: built_sites = RDoculous::BuiltSites.in(File.join(File.dirname(public), "state")))

    assert built_sites.built?(public)
    assert_equal %w[index.html latest libraries trunk], Dir.children(public).sort
  end

  def test_replaces_a_folder_it_built = in_folder do |public|
    SiteTest.build_into(public)
    SiteTest.build_into(public, project: cart)

    refute_path_exists File.join(public, "v1.1")
  end

  def test_builds_into_an_empty_folder = in_folder do |public|
    Dir.mkdir(public)
    SiteTest.build_into(public)

    assert_path_exists File.join(public, "trunk", "index.html")
  end

  def test_links_the_committed_style_sheet_from_every_page_of_every_version = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Shop\n").commit(tag: "v1.0.0")
    repository.write(".config/rdoculous/config.kdl" => %(style-sheet "doc/custom.css"\n), "doc/custom.css" => "body { color: red; }\n").commit
    File.write(File.join(repository.root, "doc/custom.css"), ".UNCOMMITTED {}\n")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    %w[trunk v1.0].each do |folder|
      assert_equal "body { color: red; }\n", File.read(File.join(public, folder, "custom.css"))
      assert_match(/rdoculous\.css.*custom\.css/m, File.read(File.join(public, folder, "index.html")))
    end
    assert_equal %w[v1.0/css/rdoc.css v1.0/rdoculous.css v1.0/custom.css], stylesheets(File.read(File.join(public, "index.html")))
  ensure
    repository&.delete
  end

  def test_renders_the_committed_template_of_the_version_index_setting_as_its_index = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Shop\n").commit(tag: "v1.0.0")
    template = "<%= name %> <%= style_sheets.join(' ') %>\n<%- versions.each do |version| -%>\n<%= [version.name, version.href, version.folder, version.latest, version.semver, version.gem_version].inspect %>\n<%- end -%>\n"
    repository.write(".config/rdoculous/config.kdl" => %(name "The Shop"\nversion-index "docs/.front-page.html.erb"\n), "docs/.front-page.html.erb" => template).commit
    File.write(File.join(repository.root, "docs/.front-page.html.erb"), "Uncommitted\n")
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_equal <<~HTML, File.read(File.join(public, "index.html"))
      The Shop v1.0/css/rdoc.css v1.0/rdoculous.css
      ["trunk", "trunk/index.html", "trunk", false, nil, nil]
      ["v1.0.0", "v1.0/index.html", "v1.0", true, "1.0.0", "1.0.0"]
    HTML
  ensure
    repository&.delete
  end

  def test_takes_each_version_s_main_page_from_its_own_files_at_the_path_of_the_setting = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Shop\n\nThe README.\n").commit(tag: "v1.0.0")
    repository.write(".config/rdoculous/config.kdl" => %(main-page "profile/README.md"\n), "profile/README.md" => "# Org\n\nThe profile.\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_includes File.read(File.join(public, "trunk", "index.html")), "The profile."
    assert_includes File.read(File.join(public, "v1.0", "index.html")), "The README."
  ensure
    repository&.delete
  end

  def test_lists_the_examples_as_the_settings_of_the_checkout_say_in_every_version = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Shop\n", "examples/app_todo/README.md" => "# Todo App\n", "examples/verify_readme/README.md" => "# Verify\n").commit(tag: "v1.0.0")
    repository.write(".config/rdoculous/config.kdl" => %(section "Examples" path="examples/**" mode="files" {\n  group "Apps" path="app_*"\n}\nhide "examples/verify_*"\n))
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    %w[trunk v1.0].each do |folder|
      page = File.read(File.join(public, folder, "index.html")).delete("\n")
      assert_match %r{<summary>Apps</summary>.*<a href="\./examples/app_todo/README_md\.html">README\.md</a>}, page
      refute_includes page, "verify_readme"
      assert_path_exists File.join(public, folder, "examples/verify_readme/README_md.html")
    end
  ensure
    repository&.delete
  end

  def test_gives_the_files_of_a_section_s_types_pages_and_lists_them_in_it = in_folder do |public|
    repository = Repository.new.write(
      ".config/rdoculous/config.kdl" => %(section "Examples" path="demos/**" with-files="rb,js"
),
      "README.md" => "# Shop
",
      "demos/widgets/barchart.rb" => "# Draws a bar chart.
puts 1
",
      "demos/app_todo/app.js" => "console.log(1)
",
      "demos/app_todo/app.ts" => "console.log(1)
",
      "test/cart_test.rb" => "puts 1
"
    ).commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))
    trunk = File.join(public, "trunk")
    sidebar = File.read(File.join(trunk, "index.html"))[%r{<nav id="sidebar-navigation".*?</nav>}m]

    assert_includes File.read(File.join(trunk, "demos/widgets/barchart_rb.html")), "<p>Draws a bar chart.</p>"
    assert_includes File.read(File.join(trunk, "demos/app_todo/app_js.html")), "console.log(1)"
    assert_equal %w[./demos/app_todo/app_js.html ./demos/widgets/barchart_rb.html], sidebar.scan(/href="([^"]+_(?:rb|js|ts)\.html)"/).flatten
    assert_includes sidebar, '<a href="./demos/widgets/barchart_rb.html">Barchart</a>'
    assert_empty Dir.glob("**/{app_ts,cart_test_rb}.html", base: trunk)
  ensure
    repository&.delete
  end

  def test_gives_no_page_to_an_example_without_a_section_that_covers_it = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Shop\n", "examples/app_all_events/README.md" => "# Every Terminal Event\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    refute_path_exists File.join(public, "trunk/examples/app_all_events/README_md.html")
  ensure
    repository&.delete
  end

  def test_gives_an_example_s_ruby_file_no_page_without_a_section_of_its_type = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Shop\n", RDoculous::SettingsFile::PATH => %(section path="examples/**"\n), "examples/app_all_events/README.md" => "# Every Terminal Event\n", "examples/app_all_events/app.rb" => "puts 1\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_path_exists File.join(public, "trunk/examples/app_all_events/README_md.html")
    refute_path_exists File.join(public, "trunk/examples/app_all_events/app_rb.html")
  ensure
    repository&.delete
  end

  # A project whose settings put trunk's docs at the site's root.
  ROOT_TRUNK = Version.new("trunk", RDoculous::SiteFolder::ROOT, { "README.md" => "# Cart\n\nOn trunk.\n", "doc/guide.md" => "# Guide\n\n$x^2$\n" })

  RELEASE = Version.new("v0.1.0", RDoculous::SiteFolder.new(["v0.1"]), { "README.md" => "# Cart\n\nRelease 0.1.0.\n" })

  def test_puts_the_docs_of_a_version_at_the_root_in_place_of_the_front_page = in_folder do |public|
    SiteTest.build_into(public, project: RootedProject.new("Cart", [ROOT_TRUNK, RELEASE]))

    assert_includes File.read(File.join(public, "index.html")), "On trunk."
    refute_path_exists File.join(public, "trunk")
    assert_path_exists File.join(public, "doc", "guide_md.html")
    assert_path_exists File.join(public, "v0.1", "index.html")
  end

  def test_leads_the_pages_at_the_root_to_the_libraries_and_the_other_versions = in_folder do |public|
    SiteTest.build_into(public, project: RootedProject.new("Cart", [ROOT_TRUNK, RELEASE]))
    guide = File.read(File.join(public, "doc", "guide_md.html"))

    assert_includes guide, 'data-libraries="../libraries"'
    assert_includes guide, '<a href="../v0.1/index.html" aria-current="false">v0.1.0</a>'
    assert_includes File.read(File.join(public, "v0.1", "index.html")), '<a href="../index.html" aria-current="false">trunk (latest)</a>'
  end

  def test_writes_the_docs_of_the_latest_version_at_the_root_again_into_latest = in_folder do |public|
    SiteTest.build_into(public, project: RootedProject.new("Cart", [ROOT_TRUNK]))

    assert_includes File.read(File.join(public, "latest", "index.html")), "On trunk."
    assert_includes File.read(File.join(public, "latest", "doc", "guide_md.html")), 'data-libraries="../../libraries"'
    assert_includes File.read(File.join(public, "doc", "guide_md.html")), 'data-libraries="../libraries"'
    refute_path_exists File.join(public, "latest", "latest")
  end

  def test_copies_the_latest_release_into_latest_beside_a_version_at_the_root = in_folder do |public|
    SiteTest.build_into(public, project: RootedProject.new("Cart", [RELEASE, ROOT_TRUNK]))

    assert_equal File.read(File.join(public, "v0.1", "index.html")), File.read(File.join(public, "latest", "index.html"))
  end

  def test_leads_every_link_of_a_site_with_a_version_at_the_root_somewhere = in_folder do |public|
    SiteTest.build_into(public, project: RootedProject.new("Cart", [ROOT_TRUNK, RELEASE]))
    notes = RDoculous::PageNotes.new
    Dir.glob("**/*.html", base: public).each { notes.html(it, File.read(File.join(public, it))) }

    assert_empty RDoculous::Pages.new(public, [notes]).broken_links
  end

  # RDoculous copies an image that has no page to the path a page gives, dot
  # and all, where RDoc writes a dot in the path of a page as an underscore.
  def test_refuses_docs_at_the_root_that_have_a_folder_the_site_puts_beside_them = %w[latest libraries v0.1].each do |name|
    in_folder do |public|
      version = Version.new("trunk", RDoculous::SiteFolder::ROOT, { "README.md" => "# Cart\n\n![Logo](#{name}/logo.png)\n", "#{name}/logo.png" => "\x89PNG\0" })
      error = assert_raises(RDoculous::Error) { SiteTest.build_into(public, project: RootedProject.new("Cart", [version, RELEASE])) }

      assert_equal "the docs at the site's root have #{name}, the path of the site's #{name}/ folder", error.message
    end
  end

  TRUNK = Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), { "README.md" => "# Cart\n\nOn trunk.\n" })

  # The settings of a project that name folio, a theme of its own
  # templates.
  module Folio
    def style(_folder) = RDoculous::Theme::Style.new(theme: RDoculous::Theme::Folio, sheets: [])
  end

  def test_keeps_one_copy_of_a_templated_theme_s_files_beside_the_versions = in_folder do |public|
    SiteTest.build_into(public, project: folio(Project).new("Cart", [TRUNK, RELEASE]))

    assert_equal %w[index.html latest libraries theme trunk v0.1], Dir.children(public).sort
    assert_empty Dir.glob("{latest,trunk,v0.1}/**/{fonts,folio.css,code-colors.css,theme.js}", base: public)
  end

  def test_leads_each_page_of_a_templated_theme_to_its_files_from_a_version_s_folder_latest_and_the_root = { Project => [TRUNK, RELEASE], RootedProject => [ROOT_TRUNK, RELEASE], LatestRootedProject => [TRUNK, RELEASE] }.each do |kind, versions|
    in_folder do |public|
      SiteTest.build_into(public, project: folio(kind).new("Cart", versions))
      loaded = loaded_files(public)

      assert_includes loaded, File.join(public, "theme", "folio.css"), kind
      assert_includes loaded, File.join(public, "theme", "fonts", "archivo-latin-wght-normal.woff2"), kind
      loaded.each { assert_path_exists it, kind }
    end
  end

  def test_refuses_docs_at_the_root_that_have_the_folder_of_a_templated_theme_s_files = in_folder do |public|
    version = Version.new("trunk", RDoculous::SiteFolder::ROOT, { "README.md" => "# Cart\n\n![Logo](theme/logo.png)\n", "theme/logo.png" => "\x89PNG\0" })
    error = assert_raises(RDoculous::Error) { SiteTest.build_into(public, project: folio(RootedProject).new("Cart", [version, RELEASE])) }

    assert_equal "the docs at the site's root have theme, the path of the site's theme/ folder", error.message
  end

  def test_puts_the_latest_release_s_docs_at_the_root_in_place_of_latest = in_folder do |public|
    SiteTest.build_into(public, project: LatestRootedProject.new("Cart", [TRUNK, RELEASE]))

    refute_path_exists File.join(public, "latest")
    %w[trunk v0.1 libraries].each { assert_path_exists File.join(public, it) }
    assert_includes File.read(File.join(public, "index.html")), "Release 0.1.0."
    assert_includes File.read(File.join(public, "trunk", "index.html")), "On trunk."
    assert_includes File.read(File.join(public, "v0.1", "index.html")), "Release 0.1.0."
  end

  def test_shows_the_latest_release_as_the_version_of_the_pages_at_the_root = in_folder do |public|
    SiteTest.build_into(public, project: LatestRootedProject.new("Cart", [TRUNK, RELEASE]))
    page = File.read(File.join(public, "index.html"))

    assert_includes page, "<summary>v0.1.0</summary>"
    assert_includes page, '<a href="trunk/index.html" aria-current="false">trunk</a>'
    assert_includes page, 'data-libraries="libraries"'
  end

  def test_puts_trunk_s_docs_at_the_root_too_before_the_first_release = in_folder do |public|
    SiteTest.build_into(public, project: LatestRootedProject.new("Cart", [TRUNK]))

    assert_includes File.read(File.join(public, "index.html")), "On trunk."
    assert_includes File.read(File.join(public, "trunk", "index.html")), "On trunk."
    refute_path_exists File.join(public, "latest")
  end

  def test_refuses_the_latest_docs_at_the_root_that_have_trunk_s_folder = in_folder do |public|
    release = Version.new("v0.1.0", RDoculous::SiteFolder.new(["v0.1"]), { "README.md" => "# Cart\n\n![Logo](trunk/logo.png)\n", "trunk/logo.png" => "\x89PNG\0" })
    error = assert_raises(RDoculous::Error) { SiteTest.build_into(public, project: LatestRootedProject.new("Cart", [TRUNK, release])) }

    assert_equal "the docs at the site's root have trunk, the path of the site's trunk/ folder", error.message
  end

  def test_leads_every_link_of_a_site_with_the_latest_release_at_the_root_somewhere = in_folder do |public|
    SiteTest.build_into(public, project: LatestRootedProject.new("Cart", [TRUNK, RELEASE]))
    notes = RDoculous::PageNotes.new
    Dir.glob("**/*.html", base: public).each { notes.html(it, File.read(File.join(public, it))) }

    assert_empty RDoculous::Pages.new(public, [notes]).broken_links
  end

  def test_puts_the_latest_release_s_pages_at_the_root_with_the_root_setting_of_latest = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Cart\n\nRelease 1.0.0.\n", "docs/how-to/install-with-mise.md" => "# Install with mise\n").commit(tag: "v1.0.0")
    repository.write(".config/rdoculous/config.kdl" => "root latest\n", "README.md" => "# Cart\n\nOn trunk.\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_includes File.read(File.join(public, "index.html")), "Release 1.0.0."
    assert_path_exists File.join(public, "docs/how-to/install-with-mise_md.html")
    assert_includes File.read(File.join(public, "trunk", "index.html")), "On trunk."
    assert_includes File.read(File.join(public, "v1.0", "index.html")), "Release 1.0.0."
    refute_path_exists File.join(public, "latest")
  ensure
    repository&.delete
  end

  def test_puts_trunk_s_pages_at_the_root_with_the_root_setting_of_trunk = in_folder do |public|
    repository = Repository.new.write("README.md" => "# Cart\n\nRelease 1.0.0.\n").commit(tag: "v1.0.0")
    repository.write(".config/rdoculous/config.kdl" => "root trunk\n", "README.md" => "# Cart\n\nOn trunk.\n", "docs/how-to/install-with-mise.md" => "# Install with mise\n").commit
    SiteTest.build_into(public, project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: nil)))

    assert_includes File.read(File.join(public, "index.html")), "On trunk."
    assert_path_exists File.join(public, "docs/how-to/install-with-mise_md.html")
    assert_includes File.read(File.join(public, "latest", "index.html")), "Release 1.0.0."
    refute_path_exists File.join(public, "trunk")
  ensure
    repository&.delete
  end

  def test_refuses_a_folder_that_holds_others_files = in_folder do |public|
    FileUtils.mkdir_p(public)
    File.write(File.join(public, "keep.txt"), "mine")
    error = assert_raises(RDoculous::Error) { SiteTest.build_into(public) }

    assert_equal "#{public} holds files that RDoculous didn't write; name an empty folder, or one RDoculous built, with --output", error.message
    assert_equal %w[keep.txt], Dir.children(public)
  end

  def test_refuses_a_site_that_it_has_no_record_of = in_folder do |public|
    SiteTest.build_into(public, project: cart, built_sites: RDoculous::BuiltSites.in(File.join(File.dirname(public), "other-state")))

    assert_raises(RDoculous::Error) { SiteTest.build_into(public, project: cart) }
    assert_path_exists File.join(public, "trunk", "index.html")
  end

  def test_refuses_a_site_it_built_that_someone_added_a_file_to = in_folder do |public|
    SiteTest.build_into(public, project: cart)
    File.write(File.join(public, "CNAME"), "docs.example.com")

    assert_raises(RDoculous::Error) { SiteTest.build_into(public, project: cart) }
    assert_equal "docs.example.com", File.read(File.join(public, "CNAME"))
  end

  def test_refuses_a_site_it_built_that_moved_to_another_path = in_folder do |public|
    SiteTest.build_into(public, project: cart)
    File.rename(public, moved = "#{public}-moved")

    assert_raises(RDoculous::Error) { SiteTest.build_into(moved, project: cart) }
    assert_path_exists File.join(moved, "trunk", "index.html")
  end

  def test_refuses_a_file = in_folder do |public|
    File.write(public, "mine")

    assert_raises(RDoculous::Error) { SiteTest.build_into(public) }
    assert_equal "mine", File.read(public)
  end

  def test_leaves_the_folder_as_it_was_when_a_build_fails = in_folder do |public|
    SiteTest.build_into(public)
    before = Dir.glob("**/*", base: public).sort

    assert_raises(RDoculous::Error) { SiteTest.build_into(public, project: Failing.new(root: "/")) }
    assert_equal before, Dir.glob("**/*", base: public).sort
    assert_equal %w[public], Dir.children(File.dirname(public))
  end

  private def cart = Project.new("Cart", [Version.new("trunk", RDoculous::SiteFolder.new(["trunk"]), { "README.md" => "# Cart\n" })])

  private def in_folder = Dir.mktmpdir { yield File.join(it, "public") }

  private def folio(kind) = Class.new(kind) { include Folio }

  # The file that each style sheet, script, and preloaded font of each page
  # in the site in +public+ leads to.
  private def loaded_files(public) = Dir.glob("**/*.html", base: public).flat_map do |page|
    File.read(File.join(public, page)).scan(/<(?:link|script)\b[^>]*?(?:href|src)="([^"?]+)/).flatten.map { File.expand_path(it, File.join(public, File.dirname(page))) }
  end.uniq

  # The shop's site, built for the test that reads it. A build shared by the
  # tests of a class runs its code in the first test alone, so Poka-Yoke
  # Mutation would count that test as the only control of the code and run no
  # other test with a defect in it.
  private def output = @output ||= SiteTest.build_into(File.join(@parent = Dir.mktmpdir("rdoculous-site-test-"), "public")).first

  private def project_name = File.basename(Shop.repository.root)

  private def stylesheets(html) = html.scan(%r{<link\s+href="(?:\.\.?/)*([^"?]+\.css)}).flatten

  private def read(path) = File.read(File.join(output, path))
end
