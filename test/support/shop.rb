# frozen_string_literal: true

require_relative "repository"

# A project with three minor versions, a prerelease, and changes in its
# checkout, whose guide and examples show an image, and whose settings give
# its examples' Ruby files pages, made once for the tests that read it, and
# deleted when they end.
module Shop
  def self.repository = @repository ||= build

  def self.build
    repository = Repository.new
    repository.write(
      ".gitignore" => "doc/ignored.md\n",
      ".config/rdoculous/config.kdl" => %(section "Examples" path="examples/**" with-files="rb"\n),
      "README.md" => "# Shop\n\nRelease 1.1.0.\n\nRead [the guide](doc/guide.md).\n",
      "doc/guide.md" => "# Guide\n\nBack to [the README](../README.md#shop).\n\n![cart](images/cart.png)\n",
      "doc/images/cart.png" => "A picture of the cart.\n",
      "doc/images/unused.png" => "A picture no page shows.\n",
      "doc/old.md" => "# Old\n",
      "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n",
      "examples/README.md" => "# Examples\n\n[![The cart](../doc/images/cart.png)](cart/app.rb)\n",
      "examples/cart/app.rb" => "# Prints the cart.\nputs Shop.cart\n",
      "sig/examples/cart/app.rbs" => "# The cart example.\nclass CartApp\nend\n",
      "test/shop_test.rb" => "# A test.\n"
    )
    repository.git("add", "--all")
    repository.git("update-index", "--add", "--cacheinfo", "120000,#{repository.git('hash-object', '-w', '--stdin', input: '../README.md').chomp},doc/link.md")
    repository.commit(tag: "v1.1.0")
    release(repository, "1.2.0", "1.2.1")
    repository.write("README.md" => "# Shop\n\nRelease 1.3.0, a preview.\n").commit(tag: "v1.3.0-rc.1")
    repository.git("tag", "nightly")
    change_the_checkout(repository)
  end

  def self.release(repository, *versions) = versions.each { repository.write("README.md" => "# Shop\n\nRelease #{it}.\n").commit(tag: "v#{it}") }

  def self.change_the_checkout(repository)
    repository.write("README.md" => "# Shop\n\nOn trunk, with an uncommitted change.\n", "doc/new.md" => "# New\n", "doc/ignored.md" => "# Ignored\n")
    FileUtils.rm_f(File.join(repository.root, "doc/old.md"))
    FileUtils.rm_f(File.join(repository.root, "doc/link.md"))
    File.symlink("../README.md", File.join(repository.root, "doc/link.md"))
    repository
  end
end

Minitest.after_run { Shop.repository.delete }
