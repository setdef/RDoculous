# frozen_string_literal: true

require_relative "test_helper"

class MainPageCopyTest < Minitest::Test
  def test_copies_the_main_page_alone_at_the_path_it_would_have_were_it_not_the_main_page
    options = RDoc::Options.new
    options.main_page = "README.md"
    store = RDoc::Store.new(options)
    files = [store.add_file("README.md"), store.add_file("doc/guide.md")]

    assert_equal ["README_md.html"], RDoculous::MainPageCopy.of(files).map(&:path)
  end
end
