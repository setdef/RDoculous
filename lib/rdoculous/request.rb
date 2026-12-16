# frozen_string_literal: true

module RDoculous
  class Request < Data.define(:command, :flags)
    def self.parse(arguments)
      from(Ferro::UsageLib::Parser.new(Help::SPEC).parse([Help::SPEC.bin, *arguments]))
    rescue Ferro::UsageLib::Miette::Error => error
      raise Mistake, "#{error.message}\nrun rdoculous --help to see how to use RDoculous"
    end

    def self.from(parsed) = new(command: parsed.cmd.name, flags: parsed.flags.to_h { |flag, value| [flag.name, value.to_s] })

    def build? = command == "build"

    def version? = flags.key?("version")

    def output = flags.fetch("output")

    def config = flags["config"]
  end
end
