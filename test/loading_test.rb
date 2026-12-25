# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class LoadingTest < Minitest::Test
  def test_loads_every_file_of_rdoculous_when_it_is_required = assert_empty UNLOADED_AFTER_REQUIRE
end
