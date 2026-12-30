# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CanonicalRoot < Data.define(:url)
    def self.of(url) = NoCanonicalRoot::NONE.or(url)

    def or(_url) = self

    def beneath(name) = with(url: "#{File.join(url, PercentEscapes.write(name))}/")

    def address(folder, page) = File.join(url, folder.join(PercentEscapes.write(page)))
  end
end
