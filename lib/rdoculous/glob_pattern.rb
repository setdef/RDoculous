# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GlobPattern < Data.define(:text)
    def include?(path) = Glob.match?(text, path)
  end
end
