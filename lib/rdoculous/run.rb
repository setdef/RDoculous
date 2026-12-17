# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Run < Data.define(:look)
    def render(part, root) = Dir.mktmpdir { document(part, part.stage(it), root) }

    private def document(part, stage, into) = Theme::Factory.new(Theme, look, part).run(stage.command(into))
  end
end
