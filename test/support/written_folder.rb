# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

# A folder that files were written into, one after another, on a disk that
# ignores case or one that doesn't. A name keeps the letters that it was first
# written with.
class WrittenFolder
  def initialize(paths, ignores_case:)
    @ignores_case = ignores_case
    @root = {}
    paths.each { |path| path.split("/").reduce(@root) { |folder, name| folder[found(folder, name) || name] ||= {} } }
  end

  def names(path) = at(path)&.keys.to_a

  def one?(path, other) = !at(path).nil? && at(path).equal?(at(other))

  def folder?(path) = !at(path).to_h.empty?

  private def at(path) = path.split("/").reject { it == "." }.reduce(@root) { |folder, name| folder && folder[found(folder, name)] }

  private def found(folder, name) = folder.keys.find { @ignores_case ? it.casecmp?(name) : it == name }
end
