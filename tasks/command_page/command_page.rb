# frozen_string_literal: true

require "ferro/usage_lib"

# The reference page of the rdoculous command, written from the spec that the
# command reads, so that the page and --help can't disagree.
module CommandPage
  FILE = "docs/reference/command.md"

  SPEC = "rdoculous.usage.kdl"

  TEMPLATE = File.expand_path("page.md.tera", __dir__)

  def self.text
    markdown = Ferro::UsageLib::Docs::Markdown
    renderer = markdown::MarkdownRenderer.new(Ferro::UsageLib::Spec.parse_file(SPEC))
    "#{renderer.with_template(markdown::MarkdownTemplate::Spec, File.read(TEMPLATE)).render_spec.strip}\n"
  end
end
