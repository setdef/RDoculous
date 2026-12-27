# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FolderCheckout
    attr_reader :head

    def initialize(root:, output:, reason:)
      @head = FolderFiles.new(root:, output:)
      @reason = reason
    end

    def root = head.root

    def announce(err) = err.puts("rdoculous: reading the files in #{root}, since #{@reason}")

    def releases(_sources, _latest_folder, _selection) = NoReleases::NONE

    def documented = @documented ||= head.among(chosen).to_set

    private def chosen = RDocFiles.new(root, RDocOptions.in(root)).to_a
  end
end
