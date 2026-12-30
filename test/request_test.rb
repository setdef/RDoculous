# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class RequestTest < Minitest::Test
  def test_builds_as_many_gems_at_once_as_the_computer_has_processors = assert_equal Etc.nprocessors, request("build").jobs

  def test_builds_as_many_gems_at_once_as_jobs_says = assert_equal [1, 12], %w[1 12].map { request("build", "--jobs", it).jobs }

  def test_refuses_any_other_number_of_jobs = %w[0 -1 1.5 two].each do |text|
    error = assert_raises(RDoculous::Mistake, text) { request("build", "--jobs=#{text}") }

    assert_equal "--jobs takes a whole number, 1 or higher, and #{text.inspect} isn't one", error.message
  end

  def test_needs_every_site_to_publish_unless_it_keeps_going = assert_equal %i[complete? any?], [request("build"), request("build", "--keep-going")].map(&:enough)

  def test_doesn_t_show_the_command_that_a_build_starts_for_one_gem = refute_includes RDoculous::Help.overview(long: true), "build-gem"

  private def request(*arguments) = RDoculous::Request.parse(arguments)
end
