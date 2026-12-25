# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "ferro/usage_lib"

module RDoculous
  module Help
    SPEC = Ferro::UsageLib::Spec.parse_file(File.expand_path("../../rdoculous.usage.kdl", File.dirname(__FILE__)))

    ROOT = SPEC.cmd

    def self.asked?(arguments) = arguments.take_while { it != "--" }.include?("--help")

    def self.page(name, long:) = render(ROOT.subcommands.fetch(name.to_s, ROOT), long)

    def self.overview(long:) = render(ROOT, long)

    def self.render(command, long) = Ferro::UsageLib::Docs::Cli.render_help(SPEC, command, long)
    private_class_method :render
  end
end
