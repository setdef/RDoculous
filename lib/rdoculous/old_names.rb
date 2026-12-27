# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class OldNames < Data.define(:changes)
    HEADING = "each of these folders kept its old name, because the system didn't let this build rename it. On a server that tells case apart, as most do, links to the folder lead nowhere. Another program, such as a web server, can have a file in it open, or a terminal can be open in it. Close the program or the terminal, and the next build gives the folder its new name:"

    def report_to(console) = (console.say(message) unless changes.empty?)

    private def message = [HEADING, *changes.map(&:to_s).sort].join("\n  ")
  end
end
