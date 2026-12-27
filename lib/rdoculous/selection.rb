# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Selection < Data.define(:series, :tags, :oldest)
    def admitted(names) = tags.among(names).select { oldest.admits?(it) }

    def folders(tags) = series.folders(tags)
  end
end
