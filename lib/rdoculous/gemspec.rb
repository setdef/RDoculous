# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "prism"

module RDoculous
  class Gemspec < Data.define(:text)
    # A summary that is one string written out.
    SUMMARY = Prism::Pattern.new("CallNode[name: :summary=, arguments: ArgumentsNode[arguments: [StringNode]]]")

    def summary = calls.map { StringArgument.new(call: it).line }.last

    private def calls = SUMMARY.scan(Prism.parse(text).value)
  end
end
