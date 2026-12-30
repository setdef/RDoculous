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
      @output = output
      @reason = reason
    end

    def root = head.root

    def within(path) = FolderCheckout.new(root: File.join(root, path), output: @output, reason: @reason)

    # Nothing says which of them the project's own person wrote, and a settings
    # file can name a template, whose Ruby a build runs.
    def above = []

    def announce(console) = console.say("reading the files in #{root}, since #{@reason}")

    def releases(_sources, _latest_folder, _selection) = NoReleases::NONE
  end
end
