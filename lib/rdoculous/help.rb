# frozen_string_literal: true

require "ferro/usage_lib"

module RDoculous
  module Help
    SPEC = Ferro::UsageLib::Spec.parse_file(File.expand_path("../../rdoculous.usage.kdl", File.dirname(__FILE__)))

    ROOT = SPEC.cmd

    def self.asked?(arguments) = arguments.take_while { it != "--" }.include?("--help")

    def self.page(name, long:) = Ferro::UsageLib::Docs::Cli.render_help(SPEC, ROOT.subcommands.fetch(name.to_s, ROOT), long)
  end
end
