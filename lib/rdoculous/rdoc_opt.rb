# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module RDocOpt
    def self.console(root, console) = quiet?(root) ? ConsoleWithoutEndings.new(console:) : console

    # RDoc looks for the folders in the options from the current one.
    def self.quiet?(root) = Dir.chdir(root) { RDoc::Options.new.parse([]).quiet }
  end
end
