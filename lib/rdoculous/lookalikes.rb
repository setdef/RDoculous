# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Lookalikes < Data.define(:all)
    HEADING = "RDoc made links of these, and they lead nowhere. To write one as code, put <tt> and </tt> around it, as in <tt>row[i]</tt>, with a backslash first when it has an @, as in <tt>\\Shop@v7</tt>:"

    def report_to(console) = (console.say([HEADING, *lines].join("\n  ")) unless all.empty?)

    private def lines = Link.ordered(all.uniq(&:text))
  end
end
