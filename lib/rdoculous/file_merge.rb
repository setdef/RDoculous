# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FileMerge < Merge
    HEADING = "#{CAUSE} files is one file on it, and the site has only one of the two. On a server that tells case apart, as most do, links to one of each pair lead nowhere. #{REMEDY}".freeze

    def heading = HEADING

    def rank = 1

    def to_s = names.join(" and ")
  end
end
