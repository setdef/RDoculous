# frozen_string_literal: true

require "stringio"
require_relative "test_helper"
require_relative "support/unraised_warnings"

class ReferenceTest < Minitest::Test
  # A version whose docs are built from +files+, and which holds +others+
  # too, such as images.
  Version = Data.define(:files, :others) do
    def folder = "v1.2"
    def label = "v1.2.3"
    def read(paths) = files.merge(others).slice(*paths)
  end

  def test_makes_the_readme_the_main_page = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\nThe shop's README.\n", "doc/guide.md" => "# Guide\n" }, site)

    assert_includes File.read(File.join(folder, "index.html")), "The shop&#39;s README."
  end

  def test_writes_a_version_with_no_readme = in_folder do |site, folder|
    write({ "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n" }, site)

    assert_path_exists File.join(folder, "Shop.html")
  end

  def test_runs_rdoc_quietly = in_folder do |site, _folder|
    assert_silent { write({ "README.md" => "# Shop\n", "lib/shop.rb" => "module Shop\nend\n" }, site) }
  end

  def test_puts_the_title_on_each_page = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n" }, site)

    assert_includes File.read(File.join(folder, "index.html")), "<title>Shop v1.2.3</title>"
  end

  def test_renders_with_rdoculous_s_theme_and_stylesheet = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n" }, site)

    assert_includes File.read(File.join(folder, "index.html")), '<nav class="rdoculous-versions"'
    assert_path_exists File.join(folder, "rdoculous.css")
  end

  def test_refuses_a_path_that_leads_out_of_the_version_s_folder = in_folder do |site, folder|
    error = assert_raises(RDoculous::Error) { write({ "../outside.md" => "# Outside\n" }, site) }

    assert_equal "../outside.md names a file outside the version's folder", error.message
  end

  def test_publishes_the_files_its_pages_show_or_link_to_where_they_lead = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\n![The shop](docs/images/shop.webp)\n", "docs/guide.md" => "![A chart](../images/chart.png)\n\n[the prices](prices.csv)\n" }, site,
      others: { "docs/images/shop.webp" => "shop", "images/chart.png" => "chart", "docs/prices.csv" => "prices", "docs/images/unused.png" => "unused" })

    assert_equal({ "docs/images/shop.webp" => "shop", "images/chart.png" => "chart", "docs/prices.csv" => "prices" }, %w[docs/images/shop.webp images/chart.png docs/prices.csv].to_h { [it, File.read(File.join(folder, it))] })
    refute_path_exists File.join(folder, "docs/images/unused.png")
  end

  def test_leaves_a_page_rdoc_wrote_in_place_of_a_file_a_page_links_to = in_folder do |site, folder|
    write({ "README.md" => "# Shop\n\nThe [static page](index.html).\n" }, site, others: { "index.html" => "The project's own page." })

    refute_equal "The project's own page.", File.read(File.join(folder, "index.html"))
  end

  def test_shows_an_image_with_its_whole_alt_text = in_folder do |site, folder|
    write({ "docs/guide.md" => "![Pym, the red rabbit, sorts the balls.](images/sorting.webp) Pym sorts.\n" }, site, others: { "docs/images/sorting.webp" => "sorting" })

    assert_includes File.read(File.join(folder, "docs/guide_md.html")), %(<img src="images/sorting.webp" alt="Pym, the red rabbit, sorts the balls."> Pym sorts.)
    assert_path_exists File.join(folder, "docs/images/sorting.webp")
  end

  def test_shows_an_image_from_the_root_of_the_version_on_the_pages_of_an_example_and_a_class = in_folder do |site, folder|
    write({ "examples/cart/app.rb" => "# Prints the cart.\n#\n# rdoc-image:/doc/images/cart.png\nputs 1\n", "lib/shop.rb" => "# A shop.\n#\n# rdoc-image:/doc/images/cart.png\nmodule Shop\nend\n" }, site, others: { "doc/images/cart.png" => "cart" })

    assert_includes File.read(File.join(folder, "examples/cart/app_rb.html")), 'src="../../doc/images/cart.png"'
    assert_includes File.read(File.join(folder, "Shop.html")), 'src="doc/images/cart.png"'
    assert_path_exists File.join(folder, "doc/images/cart.png")
  end

  def test_leads_a_link_to_a_source_file_to_the_page_of_its_class = in_folder do |site, folder|
    write({ "doc/guide.md" => "[the cart](../lib/shop/cart.rb) [its types](../sig/shop/cart.rbs)\n", "lib/shop/cart.rb" => "module Shop\n  # A cart.\n  class Cart\n  end\nend\n", "sig/shop/cart.rbs" => "module Shop\n  class Cart\n  end\nend\n" }, site)

    assert_includes File.read(File.join(folder, "doc/guide_md.html")), %(<a href="../Shop/Cart.html">the cart</a> <a href="../Shop/Cart.html">its types</a>)
    assert_path_exists File.join(folder, "Shop/Cart.html")
    refute_path_exists File.join(folder, "sig/shop/cart.rbs")
  end

  def test_says_on_the_error_stream_which_page_a_reference_to_nothing_is_on = in_folder do |site, _folder|
    err = StringIO.new
    write({ "doc/a.rdoc" => "= A\n\nSee {Gone}[rdoc-ref:Gone].\n" }, site, err:)

    assert_equal "rdoculous: v1.2.3: doc/a_rdoc.html: `rdoc-ref:Gone` can't be resolved for ``\n", err.string
  end

  def test_says_on_the_error_stream_where_in_the_project_an_include_leads_to_no_file = in_folder do |site, _folder|
    err = StringIO.new
    UnraisedWarnings.on { write({ "doc/a.rdoc" => "= A\n\n:include: missing.txt\n" }, site, err:) }

    assert_equal "rdoculous: v1.2.3: Couldn't find file to include 'missing.txt' from doc/a.rdoc\n", err.string
  end

  private def write(files, site, others: {}, err: $stderr)
    version = Version.new(files, others)
    RDoculous::Reference.new(name: "Shop", version:, switcher: RDoculous::Switcher.new(versions: [version], latest: version, current: version), err:).write(site)
  end

  private def in_folder = Dir.mktmpdir { |site| yield site, File.join(site, "v1.2") }
end
