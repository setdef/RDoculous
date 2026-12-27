# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ProjectName < Data.define(:given, :fallback)
    def self.at(root, given) = new(given:, fallback: File.basename(root))

    def in(version) = with(fallback: version.rdoc_options.title || fallback)

    def to_s = given || fallback
  end
end
