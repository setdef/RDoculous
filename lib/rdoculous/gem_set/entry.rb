# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Entry < Data.define(:name, :summary, :latest_version, :folder)
      include ByName

      def initialize(name:, folder:, summary: nil, latest_version: nil) = super

      def note = "#{" (#{latest_version})" if latest_version}#{": #{summary}" if summary}"

      def href = to(Page::MAIN)

      def to(page) = PercentEscapes.write(File.join(folder, page))
    end
  end
end
