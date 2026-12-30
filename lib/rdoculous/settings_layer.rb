# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SettingsLayer < Data.define(:nodes, :head, :file)
    def all(name, rank) = SettingsIn.new(document: self, rank:).named(name)

    def only(names) = with(nodes: nodes.select { names.include?(it.name.value) })

    def given_file(name) = GivenFile.new(path: all(name, 0).fetch(0).string, head:)

    def complaints(faults) = file.lines(faults)

    def lacking(name) = complaints(all(name, 0).filter_map { CommittedFile.new(setting: it, head:).fault })
  end
end
