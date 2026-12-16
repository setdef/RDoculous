# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parts"

class PartTest < Minitest::Test
  def test_stops_a_build_with_the_error_rdoc_wrapped_and_the_label_of_the_version
    error = wrapped { raise RDoculous::Error, "README.md has a fault" }

    stopped = Parts.docs.stopped_by(error)

    assert_instance_of RDoculous::Error, stopped
    assert_equal "v1.0: README.md has a fault", stopped.message
  end

  def test_leaves_an_error_rdoc_raised_for_another_fault_as_it_is
    error = wrapped { raise "another" }

    assert_same error, Parts.docs.stopped_by(error)
  end

  private def wrapped
    yield
  rescue => fault
    begin
      raise RDoc::Error, "error generating a.html: #{fault.message}"
    rescue RDoc::Error => error
      error
    end
  end
end
