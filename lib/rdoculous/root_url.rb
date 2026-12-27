# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class RootUrl < Data.define(:text, :page, :surroundings)
    # Two slashes lead to another host, and one alone leads to no file.
    FROM_ROOT = %r{\A/(?<path>[^/?#][^?#]*)(?<rest>.*)}m

    def relative = (match = FROM_ROOT.match(text)) ? "#{from_page(match[:path].to_s)}#{match[:rest]}" : text

    private def from_page(path) = RelativeUrl.between(page, surroundings.from_project(path))
  end
end
