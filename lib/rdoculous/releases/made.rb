# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Releases
    class Made
      def initialize(&release)
        @release = release
        @releases = {}
      end

      def of(tag, folder) = @releases.fetch([tag, folder]) { @releases[[tag, folder]] = @release.call(tag, folder) }
    end
  end
end
