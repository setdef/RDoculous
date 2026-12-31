# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/gem_repository"

class BuildOfASetTest < Minitest::Test
  SETTINGS = <<~KDL
    name "Shop"
    theme "folio"
    style-sheet "docs/shop.css"
    canonical-root "https://example.com/docs/"

    gems "gems/*" {
      exclude "docs/contributors"
    }
  KDL

  SHARED = "rdoculous-#{RDoculous::VERSION}".freeze

  # A set that no test changes, and its sites.
  def self.built = @built ||= repository.tap { @result = it.rdoculous("build", "--jobs", "2") }

  def self.result = built.then { @result }

  def self.repository
    repository = GemRepository.of(SETTINGS, cart: %(name "shop-cart"\ntags "cart/v*"\nexclude "docs/draft.md"\n), api: %(tags "api/v*"\ntheme "kumiko"\n))
    repository.write(
      "docs/shop.css" => "h1 { color: teal; }\n",
      "gems/api/docs/guide.md" => "# Guide\n\n$x^2$\n",
      "gems/cart/cart.gemspec" => %(Gem::Specification.new { |spec| spec.summary = "Fills a <cart>" }\n),
      "gems/cart/docs/contributors/plans.md" => "# Plans\n",
      "gems/cart/docs/draft.md" => "# Draft\n",
      "gems/bare/README.md" => "# Bare\n"
    )
    repository.commit(tag: "cart/v1.0.0").commit(tag: "cart/v1.1.0")
  end

  Minitest.after_run { @built&.delete }

  def test_builds_a_site_for_each_gem_and_what_is_beside_them = assert_equal(["api", "cart", "created.rid", "index.html", "index.md", "llms.txt", SHARED].sort, Dir.children(File.join(built.root, "tmp/site")).sort)

  def test_says_when_it_starts_and_ends_each_gem_and_keeps_its_messages_together
    status, _out, said = result

    assert_equal 0, status
    assert_equal ["leaving out gems/bare, which has no settings file", "reading the gems, 2 in all", "building api", "building shop-cart"], said.first(4)
    assert_equal "wrote the sites and their list to ROOT/tmp/site", said.last

    # A Hash, since the operating system decides which gem's process ends first.
    builds = said[4..-2].slice_after(/\Abuilt /).to_h { |*messages, ending| [ending[/\Abuilt ([\w-]+), \d of 2\z/, 1], messages] }

    assert_equal({ "api" => ["api: building trunk"], "shop-cart" => ["shop-cart: building v1.1.0", "shop-cart: building trunk", "shop-cart: building v1.0.0"] }, builds.transform_values { it.grep(/: building /) })
    assert_empty(builds.flat_map { |name, messages| messages.grep_v(/\A#{name}: /) })
    assert_equal ["1 of 2", "2 of 2"], said.grep(/\Abuilt/).map { it[/\d of \d/] }
  end

  def test_ends_with_the_counts_of_each_gem_under_its_name = assert_equal ["api", "Files:", "shop-cart", "Files:"], result[1].scan(/^(?:api|shop-cart|Files:)/)

  def test_lists_each_gem_with_its_name_its_summary_and_its_latest_version_in_the_order_of_the_names
    page = built.read("tmp/site/index.html")

    assert_equal [%w[api/index.html api], %w[cart/index.html shop-cart]], page.scan(%r{<li><a href="([^"]+)">([^<]+)</a>})
    assert_equal %w[trunk v1.1.0], page.scan(/latest-version">([^<]+)</).flatten
    assert_includes page, "<p>Fills a &lt;cart&gt;</p>"
    assert_includes page, "<h1>Shop documentation</h1>"
    assert_includes page, %(<link rel="canonical" href="https://example.com/docs/index.html">)
  end

  def test_leads_from_the_lists_in_markdown_to_files_of_each_gem = %w[index.md llms.txt].each do |file|
    links = built.read("tmp/site/#{file}").scan(/\]\(([^)]+)\)/).flatten

    assert_equal ["api/#{file}", "cart/#{file}"], links
    links.each { assert built.exist?("tmp/site/#{it}"), it }
  end

  def test_has_every_file_that_a_page_loads = built.files("tmp/site").grep(/\.html\z/).grep_v(/\A#{SHARED}/o).each do |page|
    folder = File.join("tmp/site", File.dirname(page))
    loaded = built.read("tmp/site/#{page}").scan(/<(?:script|link)[^>]* (?:src|href|data-libraries)="([^"]+)"/).flatten.grep_v(/\Ahttps:/)
    libraries = built.read("tmp/site/#{page}")[/data-libraries="([^"]+)"/, 1]

    refute_nil libraries, page
    [*loaded, "#{libraries}/mathjax/tex-svg-nofont.js"].each { assert built.exist?(File.join(folder, it.sub(/\?.*/, ""))), "#{page} loads #{it}" }
  end

  def test_has_the_libraries_and_each_theme_once_for_all_the_sites
    files = built.files("tmp/site")

    assert_equal ["#{SHARED}/libraries/mathjax/tex-svg-nofont.js"], files.grep(/tex-svg-nofont/)
    assert_equal ["#{SHARED}/theme/folio.css", "#{SHARED}/theme/kumiko.css"], files.grep(/(?:folio|kumiko)\.css/)
  end

  def test_leaves_out_what_the_set_or_the_gem_excludes = assert_empty built.files("tmp/site/cart").grep(/plans|draft/)

  def test_styles_the_sites_and_the_list_alike = [%w[api/trunk/index.html kumiko], %w[cart/v1.1/index.html folio], %w[index.html folio]].each do |page, theme|
    text = built.read("tmp/site/#{page}")

    assert_includes text, "/theme/#{theme}.css"
    assert_match(/href="[^"]*shop\.css/, text)
  end

  def test_links_a_site_to_nothing_beside_it_but_the_files_that_all_of_them_load = %w[api cart].each do |site|
    pages = built.files("tmp/site/#{site}").grep(/\.html\z/).map { "/#{site}/#{it}" }
    links = pages.flat_map { |page| hrefs(page).map { Pathname(File.dirname(page)).join(it).cleanpath.to_s } }

    refute_empty links
    assert_empty links.uniq.grep_v(%r{\A/(?:#{site}|#{SHARED})(?:/|\z)})
  end

  def test_gives_the_same_files_however_many_gems_it_builds_at_once
    built.rdoculous("build", "--jobs", "1", "--output", "one")
    files = built.files("one").grep_v(/created\.rid\z/)

    assert_equal built.files("tmp/site").grep_v(/created\.rid\z/), files
    files.each { assert_equal built.read("tmp/site/#{it}").b, built.read("one/#{it}").b, it }
  ensure
    FileUtils.rm_rf(File.join(built.root, "one"))
  end

  def test_builds_one_gem_alone_for_its_place_among_the_others = changing(GemRepository.of(%(theme "folio"\ncanonical-root "https://example.com/"\ngems "gems/*" {\n  exclude "docs/contributors"\n}\n), cart: "", api: "")) do |repository|
    repository.write("gems/cart/docs/contributors/plans.md" => "# Plans\n").commit
    repository.rdoculous("build", "--output", "public")
    others = snapshot(repository, "public").reject { |path, _| path.start_with?("cart/") }
    status, = repository.rdoculous("build", "--output", "../../public/cart", folder: "gems/cart")

    assert_equal 0, status
    assert_equal others, snapshot(repository, "public").reject { |path, _| path.start_with?("cart/") }
    assert_equal ["libraries", "theme/folio.css"], ["libraries", "theme/folio.css"].select { repository.exist?("public/cart/#{it}") }
    assert_match(%r{data-libraries="\.\./libraries"}, repository.read("public/cart/trunk/index.html"))
    assert_includes repository.read("public/cart/trunk/index.html"), "https://example.com/cart/trunk/index.html"
    assert_empty repository.files("public/cart").grep(/plans/)
  end

  def test_shows_what_is_wrong_with_every_gem_and_leaves_the_output_folder_as_it_was = changing(broken) do |repository|
    before = snapshot(repository, "tmp")
    status, out, said = repository.rdoculous("build")

    assert_equal [1, ""], [status, out]
    assert_equal before, snapshot(repository, "tmp")
    assert_equal(
      ["api:", "trunk/README_md.html links to ./gone.md, which leads nowhere", "trunk/index.html links to ./gone.md, which leads nowhere", "zoo:", "trunk/README_md.html links to ./lost.md, which leads nowhere", "trunk/index.html links to ./lost.md, which leads nowhere", "built 1 of 3 gems", "left ROOT/tmp/site as it was"],
      said.last(8)
    )
    assert_equal ["built cart", "couldn't build api", "couldn't build zoo"], said.grep(/ of 3\z/).map { it.sub(/, .*/, "") }.sort
  end

  def test_publishes_the_gems_that_build_when_it_keeps_going = changing(broken) do |repository|
    api = snapshot(repository, "tmp/site/api")
    repository.write("gems/cart/docs/new.md" => "# New\n").commit
    status, out, said = repository.rdoculous("build", "--keep-going")

    assert_equal 1, status
    assert_equal ["zoo:", "built 1 of 3 gems"], [said[-4], said[-1]]
    assert_equal %w[cart], out.scan(/^(?:api|cart|zoo)$/)
    assert_equal api, snapshot(repository, "tmp/site/api")
    assert repository.exist?("tmp/site/cart/trunk/docs/new_md.html")
    refute repository.exist?("tmp/site/zoo")
    assert_equal [["api/index.html", "api", "v0.1.0"], ["cart/index.html", "cart", "trunk"]], repository.read("tmp/site/index.html").scan(%r{<li><a href="([^"]+)">([^<]+)</a>\s*<span class="rdoculous-latest-version">([^<]+)}m)
  end

  def test_lists_a_kept_site_by_name_when_the_site_says_nothing_about_itself = changing(broken) do |repository|
    File.write(File.join(repository.root, "tmp/site/api/rdoculous.json"), "[]")
    repository.rdoculous("build", "--keep-going")

    assert_includes repository.read("tmp/site/index.md"), "- [api](api/index.md)\n"
  end

  def test_publishes_nothing_when_no_gem_builds = changing(GemRepository.of(%(gems "gems/*"\n))) do |repository|
    repository.gem("gems/api", "", readme: "[Gone](gone.md)\n").commit
    status, _, said = repository.rdoculous("build", "--keep-going")

    assert_equal [1, "left ROOT/tmp/site as it was"], [status, said.last]
    assert_equal %w[created.rid], repository.files("tmp/site")
  end

  def test_shows_the_fault_of_a_process_that_ends_without_a_result = changing(GemRepository.of(%(gems "gems/*"\n), cart: "")) do |repository|
    job = RDoculous::GemSet::Job.new(name: "cart", folder: "gems/cart", site: RDoculous::GemSet::GemSite.new(path: File.join(repository.root, "a file/site")), origin: RDoculous::GemSet::Origin.new(root: repository.root, config: nil, output: File.join(repository.root, "public")))
    File.write(File.join(repository.root, "a file"), "")
    outcome = RDoculous::GemSet::Workshop.new(size: 1, console: RDoculous::NoConsole::NONE).build([job])

    refute_predicate outcome, :any?
    assert_equal "cart:", outcome.complaints.first
    assert_match(/Errno::.*its build ended early \(pid \d+ exit 1\)\z/m, outcome.complaints[..-2].join("\n"))
  end

  def test_stops_before_it_builds_when_a_settings_file_is_wrong = changing(GemRepository.of(%(tags "v*"\ngems "gems/*"\n), cart: "nope 1\n")) do |repository|
    status, _, said = repository.rdoculous("build")

    assert_equal 1, status
    assert_equal "reading the gems, 1 in all", said.shift
    assert_equal [".config/rdoculous/config.kdl:1", "gems/cart/.config/rdoculous/config.kdl:1"], said.map { it[/\A\S+:\d+/] }
    refute repository.exist?("tmp")
    assert_equal ["../../.config/rdoculous/config.kdl:1", ".config/rdoculous/config.kdl:1"], repository.rdoculous("build", folder: "gems/cart").last.map { it[/\A\S+:\d+/] }
  end

  def test_says_a_setting_that_the_root_s_file_can_t_have_before_what_is_wrong_beside_it = changing(GemRepository.of(%(style-sheet "nope.css"\nnmae "x"\ngems "gems/*"\n), cart: "")) do |repository|
    status, _, said = repository.rdoculous("build")

    assert_equal [1, [".config/rdoculous/config.kdl:2: RDoculous has no setting named nmae"]], [status, said.grep_v(/\Areading/)]
  end

  def test_prints_the_mistakes_of_the_root_s_file_alone_when_what_gems_takes_is_wrong = changing(GemRepository.of(%(gems "gems/*"\n), cart: "nope 1\n")) do |repository|
    repository.gem("tool", "").commit
    ['"."', '""', "7", "", '"gems/*" "../*"'].product([[".", ""], ["gems/cart", "../../"], ["tool", "../"]]).each do |taken, (folder, up)|
      repository.write(GemRepository::SETTINGS => "gems #{taken}\n")
      status, _, said = repository.rdoculous("build", folder:)

      assert_equal [1, ["#{up}.config/rdoculous/config.kdl:1: gems takes"]], [status, said.map { it[/\A\S+ gems takes/] || it }], "gems #{taken} in #{folder}"
    end
    assert_empty %w[tmp gems/cart/tmp tool/tmp].select { repository.exist?(it) }
  end

  def test_prints_every_mistake_of_the_root_s_file_beside_a_wrong_gems = changing(GemRepository.of(%(style-sheet "nope.css"\ntags "v*"\ngems "."\n), cart: "nope 1\n")) do |repository|
    lines = [".", "gems/cart"].map { |folder| repository.rdoculous("build", folder:).last.map { it[%r{\A(?:\.\./\.\./)?\.config/rdoculous/config\.kdl:\d: [\w-]+}] } }

    assert_equal ["1: style-sheet", "2: tags", "3: gems"].map { ".config/rdoculous/config.kdl:#{it}" }, lines.first
    assert_equal lines.first.map { "../../#{it}" }, lines.last
  end

  def test_builds_a_gem_with_the_file_that_config_gives_whatever_the_root_s_gems_takes = changing(GemRepository.of(%(gems "."\n), cart: "")) do |repository|
    repository.write("mine.kdl" => "").commit

    assert_equal 0, repository.rdoculous("build", "--config", "../../mine.kdl", folder: "gems/cart").first
  end

  def test_takes_the_file_that_config_gives_in_place_of_the_folder_s = changing(GemRepository.of(%(name "Shop"\ngems "gems/*"\n), cart: %(name "a cart"\n))) do |repository|
    repository.write("set.kdl" => %(name "Given"\ngems "gems/*" {\n  versions "trunk"\n}\n), "gem.kdl" => %(name "given cart"\n))
    repository.rdoculous("build", "--config", "set.kdl")
    repository.rdoculous("build", "--config", "../../gem.kdl", folder: "gems/cart")

    assert_includes repository.read("tmp/site/index.html"), "<h1>Given documentation</h1>"
    assert_includes repository.read("tmp/site/index.html"), ">a cart</a>"
    assert_includes repository.read("gems/cart/tmp/site/index.html"), "<h1>given cart documentation</h1>"
    assert_match(/gems covers no folder/, repository.rdoculous("build", "--config", "../../set.kdl", folder: "gems/cart").last.last)
  end

  def test_takes_nothing_from_the_set_in_a_gem_s_folder_with_config = changing(GemRepository.of(%(version-index "theirs.erb"\ngems "gems/*" {\n  exclude "docs"\n}\n), cart: "")) do |repository|
    repository.write("theirs.erb" => "the set's template", "gems/cart/docs/guide.md" => "# Guide\n", "mine.kdl" => "").commit
    status, = repository.rdoculous("build", "--config", "../../mine.kdl", folder: "gems/cart")

    assert_equal 0, status
    refute_includes repository.read("gems/cart/tmp/site/index.html"), "the set's template"
    assert repository.exist?("gems/cart/tmp/site/trunk/docs/guide_md.html")
  end

  def test_writes_the_list_with_the_project_s_template
    template = "<%= name %>|<% gems.each do |gem| %><%= [gem.name, gem.summary.inspect, gem.latest_version, gem.href].join(',') %>|<% end %><%= [*style_sheets, *scheme_scripts, script, libraries, canonical_url.inspect].join(' ') %><%= markdown_actions[/<button/] %>"
    changing(GemRepository.of(%(name "Shop"\ngem-index "list.erb"\nstyle-sheet "a/shop.css"\ngems "gems/*"\n), cart: "")) do |repository|
      repository.write("list.erb" => template, "a/shop.css" => "").commit
      repository.rdoculous("build")
      paths = %w[css/rdoc.css rdoculous.css shop.css front-scheme.js rdoculous.js libraries].map { "#{SHARED}/#{it}" }

      assert_equal "Shop|cart,nil,trunk,cart/index.html|#{paths.join(' ')} nil<button", repository.read("tmp/site/index.html")
      paths.each { assert repository.exist?("tmp/site/#{it}"), it }
    end
  end

  def test_builds_the_sites_of_a_folder_that_no_repository_holds = changing(GemRepository.of(%(gems "gems/*"\n), cart: "")) do |repository|
    FileUtils.rm_rf(File.join(repository.root, ".git"))
    2.times { assert_equal 0, repository.rdoculous("build").first }

    assert_equal 1, repository.rdoculous("build").last.grep(/no git repository holds it/).size
    assert repository.exist?("tmp/site/cart/trunk/Cart.html")
  end

  def test_prints_no_counts_when_rdocopt_has_rdoc_be_quiet
    was = ENV.fetch("RDOCOPT", nil)
    ENV["RDOCOPT"] = "--quiet"
    changing(GemRepository.of(%(gems "gems/*"\n), cart: "")) { assert_equal [0, ""], it.rdoculous("build").first(2) }
  ensure
    ENV["RDOCOPT"] = was
  end

  def test_stops_every_gem_on_ctrl_c_and_leaves_the_output_folder_as_it_was = changing(broken) do |repository|
    before = snapshot(repository, "tmp")
    # With a place for each gem, the last starts before the build waits for any.
    status, _, said = repository.rdoculous("build", "--jobs", "3", err: CtrlCAfter.new("rdoculous: building zoo"))

    assert_equal [130, ["reading the gems, 3 in all", "building api", "building cart", "building zoo", "stopping", "build stopped"]], [status, said]
    assert_equal before, snapshot(repository, "tmp")
    assert_raises(Errno::ECHILD) { Process.wait }
  end

  # Raises Interrupt as Ruby does on Ctrl-C, once a build has said +line+.
  class CtrlCAfter < StringIO
    def initialize(line)
      super()
      @line = line
    end

    def puts(*lines) = super.tap { raise Interrupt if lines == [@line] }
  end

  private def built = self.class.built

  private def result = self.class.result

  # The relative links of a page.
  private def hrefs(page) = built.read("tmp/site#{page}").scan(/href="([^"#?]+)/).flatten.grep_v(/\A\w+:/)

  # A set that was built, and of which two gems then got a broken link.
  private def broken
    repository = GemRepository.of(%(gems "gems/*"\n), api: %(tags "api/v*"\n), cart: "").commit(tag: "api/v0.1.0")
    repository.rdoculous("build")
    repository.gem("gems/api", %(tags "api/v*"\n), readme: "[Gone](gone.md)\n").gem("gems/zoo", "", readme: "[Lost](lost.md)\n").commit
  end

  private def changing(repository)
    yield repository
  ensure
    repository.delete
  end

  private def snapshot(repository, folder) = repository.files(folder).to_h { [it, repository.read("#{folder}/#{it}").b] }
end
