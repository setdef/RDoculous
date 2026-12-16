# frozen_string_literal: true

require_relative "test_helper"

class LoadingTest < Minitest::Test
  def test_loads_every_file_of_rdoculous_when_it_is_required = assert_empty UNLOADED_AFTER_REQUIRE
end
