# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Hosting < Data.define(:root, :ref, :prefix)
    # Each host's folder for the files of a tag or a commit.
    HOSTS = { "github.com" => "blob", "gitlab.com" => "-/blob", "codeberg.org" => "src" }.freeze

    def file(path) = "#{root}/#{PercentEscapes.write(ref)}#{PercentEscapes.write(from_top(path))}"

    def lines(excerpt) = "#{file(excerpt.path)}##{excerpt.ends.map { "L#{it}" }.join('-')}"

    # The slash keeps the top of the repository, which a path can lead to, from
    # being a dot.
    private def from_top(path) = Pathname("/#{prefix}#{path}").cleanpath.to_s
  end
end
