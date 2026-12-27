# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class WithheldFiles < Data.define(:doubtful, :documented)
    NONE = new(doubtful: NoFile, documented: NoFile)

    def include?(path) = doubtful.include?(path) && !documented.include?(path)
  end
end
