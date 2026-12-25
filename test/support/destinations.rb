# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Destinations
  def self.to(pages, hosting: RDoculous::NoHosting::NONE) = RDoculous::MarkdownFiles::Destinations.new(pages:, sources: RDoculous::MarkdownFiles::SourceLinks.new(hosting:))
end
