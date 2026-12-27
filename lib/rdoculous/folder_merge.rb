# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FolderMerge < Merge
    HEADING = "#{CAUSE} folders is one folder on it. On a server that tells case apart, as most do, links to one folder of each pair lead nowhere. #{REMEDY}".freeze

    def heading = HEADING

    def rank = 0

    def to_s = names.map { "#{it}/" }.join(" and ")
  end
end
