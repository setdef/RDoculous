# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "simplecov"

# Only a run of every test can reach these minimums, so `rake test` loads this
# file and a run of some of the tests doesn't.
SimpleCov.start do
  # SimpleCov would warn about the age of a result that an earlier run left in
  # coverage/, and a warning fails the run.
  merging false
  # Counts a file that no test loads, too.
  cover "lib/**/*.rb"
  coverage :line do
    minimum 100, per: :file
  end
  coverage :branch do
    minimum 100, per: :file
  end
end
