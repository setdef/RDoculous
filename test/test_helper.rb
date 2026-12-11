# frozen_string_literal: true

# Minitest's -W turns a Ruby warning into a failure, but only once the tests
# run. Loading this first makes a warning raised while loading anything below
# (SimpleCov's deprecation notices included) fail the run too.
require "minitest"
require "minitest/error_on_warning"

require "simplecov"
SimpleCov.start do
  # The suite runs in one process, so there is nothing to merge, and a
  # result left in coverage/ by an earlier run would otherwise only raise a
  # warning about its age, which fails the run.
  merging false
  # SimpleCov counts each file under lib/, and counts one that no test
  # loads as one with no line run.
  cover "lib/**/*.rb"
  coverage :line do
    minimum 100, per: :file
  end
  coverage :branch do
    minimum 100, per: :file
  end
end

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "rdoculous"
require "minitest/autorun"
