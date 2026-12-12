# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Run < Data.define(:look, :github_markdown)
    def render(part, root) = Dir.mktmpdir { document(part, part.stage(it), part.into(root)) }

    private def document(part, stage, into) = Theme::Factory.new(look, part, github_markdown).run(stage.command(into))
  end
end
