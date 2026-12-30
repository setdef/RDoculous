# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module RDocOpt
    NAME = "RDOCOPT"

    def self.console(root, console) = quiet?(root) ? ConsoleWithoutEndings.new(console:) : console

    # RDoc would read the variable and the arguments as one command line, where
    # an option that lacks its value at the variable's end takes an argument of
    # RDoculous's.
    def self.parse(options, arguments)
      Silence.during { options.parse([]) }
      apart { options.parse(arguments) }
    end

    # RDoc looks for the folders in the options from the current one.
    def self.quiet?(root) = read(root).quiet

    # RDoc finds a fault in exclude only once it needs the patterns.
    def self.read(root) = Dir.chdir(root) { Refusal.guard { RDoc::Options.new.parse([]).tap(&:exclude) } }

    def self.apart
      held = ENV.delete(NAME)
      yield
    ensure
      ENV[NAME] = held
    end

    private_class_method :read, :apart
  end
end
