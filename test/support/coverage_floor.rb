# frozen_string_literal: true

require "simplecov"

# Fails a run that leaves a line or a branch of lib/ untested. Only a run of
# every test can pass, so `rake test` loads it, and a run of some of the tests
# doesn't.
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
