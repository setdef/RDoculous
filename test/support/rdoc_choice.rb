# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# What a run of a version reads, without its parsing or its pages.
module RDocChoice
  # The path of each file that RDoc chooses, before the settings add to them.
  def self.in(version) = gathering(version) { |rdoc, _files| rdoc.options.part.documented.sort }

  # The contents of each file that the run reads, by its path.
  def self.files(version) = gathering(version) { |_rdoc, files| files.to_h { [it, File.binread(it)] } }

  def self.gathering(version) = RDoculous::Worktree.of(version) do |folder|
    rdoc = RDoc::RDoc.new.tap { it.options = RDoculous::Docs.new(version:).options.parse(["--root", folder, folder]).finish }
    yield rdoc, rdoc.gather_files(rdoc.options.files)
  end

  private_class_method :gathering
end
