# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rdoc/task"
require_relative "tasks/project_files"
RDoc::Task.new do |rdoc|
  rdoc.rdoc_dir = ENV["RDOC_OUTPUT"] || "tmp/rdoc"
  # The doc comments live in sig/, beside the signatures, so RDoc reads
  # both and the coverage check counts what sig/ documents.
  rdoc.rdoc_files.include(*ProjectFiles.matching("lib/**/*.rb", "sig/**/*.rbs"))
end

Dir.glob("tasks/**/*.rake").each { |r| import r }

# Default runs gates only, never fixers.
task default: %w[gate]
