# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class PatienceTest < Minitest::Test
  Clock = Data.define(:slept) do
    def sleep(seconds) = slept << seconds
  end

  def test_gives_what_the_block_gives_without_a_pause_when_nothing_is_in_the_way = assert_equal([:moved, []], outlast(refusals: 0))

  def test_pauses_and_tries_again_until_nothing_is_in_the_way = assert_equal([:moved, [1, 2]], outlast(refusals: 2))

  def test_tries_once_more_after_the_last_pause = assert_equal([:moved, [1, 2, 4]], outlast(refusals: 3))

  def test_is_spent_when_something_is_still_in_the_way_after_the_last_pause
    clock = Clock.new([])

    assert_raises(RDoculous::Patience::Spent) { patience(clock).outlast(Errno::EACCES) { raise Errno::EACCES } }
    assert_equal [1, 2, 4], clock.slept
  end

  def test_raises_any_other_error_at_once
    clock = Clock.new([])

    assert_raises(Errno::ENOSPC) { patience(clock).outlast(Errno::EACCES) { raise Errno::ENOSPC } }
    assert_empty clock.slept
  end

  def test_pauses_for_ten_seconds_on_windows = assert_in_delta(10, RDoculous::Patience.on(windows: true).pauses.sum)

  def test_tries_once_on_another_system
    tries = 0

    assert_raises(Errno::EACCES) { RDoculous::Patience.on(windows: false).outlast(Errno::EACCES) { (tries += 1) && raise(Errno::EACCES) } }
    assert_equal 1, tries
    assert_equal(:moved, RDoculous::Patience.on(windows: false).outlast(Errno::EACCES) { :moved })
  end

  def test_shares_its_pauses_among_the_tasks_that_wait_with_it
    clock = Clock.new([])
    shared = patience(clock).shared
    tries = 0

    assert_equal(:moved, shared.outlast(Errno::EACCES) { ((tries += 1) > 1) ? :moved : raise(Errno::EACCES) })
    2.times { assert_raises(RDoculous::Patience::Spent) { shared.outlast(Errno::EACCES) { raise Errno::EACCES } } }
    assert_equal [1, 2, 4], clock.slept
  end

  def test_has_no_pauses_to_share_on_another_system = assert_raises(Errno::EACCES) { RDoculous::Patience.on(windows: false).shared.outlast(Errno::EACCES) { raise Errno::EACCES } }

  private def outlast(refusals:)
    clock = Clock.new([])
    tries = 0
    [patience(clock).outlast(Errno::EACCES) { ((tries += 1) > refusals) ? :moved : raise(Errno::EACCES) }, clock.slept]
  end

  private def patience(clock) = RDoculous::Patience.new(pauses: [1, 2, 4], clock:)
end
