# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class GemCrewTest < Minitest::Test
  # Work that ends when the test says so, or when the crew stops it.
  class Work
    def initialize(name, log)
      @name = name
      @log = log
      @ends = Queue.new
    end

    attr_reader :name

    def start
      @log << "start #{name}"
      @ending = Thread.new { @ends.pop.tap { |status| @log << "gone #{name}" if status == :stopped } }
      self
    end

    def end_with(status) = @ends << status

    def stop
      @log << "stop #{name}"
      end_with(:stopped)
    end

    # Two threads of a shift wait for work that it stops, and both have to get the
    # status.
    def wait = @ending.value
  end

  # Notes how far a crew is, and lets the block act on it.
  class Progress
    def initialize(log, &ended)
      @log = log
      @ended = ended
    end

    def started(_task) = nil

    def ended(task, status) = (@log << "end #{task.name} #{status}").then { @ended.call(task) }

    def stopping = @log << "stopping"
  end

  def setup = @log = []

  def test_does_as_many_tasks_at_once_as_it_has_places_and_starts_them_in_order
    tasks = works("a", "b", "c")
    tasks[1].end_with(0)
    crew(2) { |task| { "b" => tasks[2], "c" => tasks[0] }[task.name]&.end_with(0) }.work_through(tasks)

    assert_equal ["start a", "start b", "end b 0", "start c", "end c 0", "end a 0"], @log
  end

  def test_does_nothing_without_tasks
    crew(2).work_through([])

    assert_empty @log
  end

  def test_stops_the_others_and_waits_for_them_when_someone_interrupts_it
    tasks = works("a", "b", "c")
    tasks.first.end_with(0)

    assert_raises(Interrupt) { crew(2) { raise Interrupt }.work_through(tasks) }
    assert_equal ["start a", "start b", "end a 0", "stopping", "stop b", "gone b"], @log
  end

  def test_stops_the_others_when_something_else_fails
    tasks = works("a", "b")
    tasks.first.end_with(0)

    assert_raises(IOError) { crew(2) { raise IOError }.work_through(tasks) }
    assert_equal ["stop b", "gone b"], @log.last(2)
  end

  private def works(*names) = names.map { Work.new(it, @log) }

  private def crew(size, &ended) = RDoculous::GemSet::Crew.new(size, Progress.new(@log, &(ended || proc {})))
end
