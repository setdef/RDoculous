# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class PagesFolder < Data.define(:prefix)
    # The path of a file from the project's root never starts with ./, so that
    # prefix holds none.
    def self.at(path) = new(prefix: "#{Pathname(path).cleanpath}/")

    def holds?(file) = file.start_with?(prefix)

    def short(file) = (file.delete_prefix(prefix) if holds?(file))

    def whole(name) = "#{prefix}#{name}"

    def selects?(file) = holds?(file) && Sources.page?(file)

    NONE = at(".")
  end
end
