# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "simplecov"
require_relative "../../tasks/project_files"

# Only a run of every test can reach these minimums, so `rake test` loads this
# file and a run of some of the tests doesn't. It loads in each process of that
# run, and SimpleCov has the first wait for the others, and checks the minimums
# there, over the coverage of all of them.
SimpleCov.start do
  # On a busy computer, the last process can end more than ten minutes after the
  # first, and SimpleCov leaves out results older than that. The task deletes an
  # earlier run's results, so every result is this run's, whatever its age.
  merge_timeout 86_400
  # Counts a file that no test loads, too.
  cover(*ProjectFiles.matching("lib/**/*.rb"))
  coverage :line do
    minimum 100, per: :file
  end
  coverage :branch do
    minimum 100, per: :file
  end
end
