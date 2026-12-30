# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "fileutils"

module RDoculous
  class GemSet
    class SiteInPlace < Data.define(:path)
      def write(&)
        FileUtils.mkdir_p(path)
        mark(Time.now, &)
      end

      private def mark(started)
        yield path
        RDocFolder.new(path).mark(started)
      end
    end
  end
end
