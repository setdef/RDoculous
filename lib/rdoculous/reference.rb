# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Reference
    def initialize(name:, version:, switcher:, style_sheets:, err: $stderr)
      @look = Theme::Look.new(name:, switcher:, style_sheets:)
      @version = version
      @err = err
    end

    def write(site)
      store = render(docs, site)
      report(store)
      publish(store, File.join(site, @version.folder))
    end

    private def docs = Docs.new(label: @version.label, files: @version.files, main_page: @version.main_page)

    private def render(part, site) = Dir.mktmpdir { document(part, part.stage(it), into(site, part)) }

    private def into(site, part) = Pathname(site).join(@version.folder, part.folder).to_s

    private def document(part, stage, into) = Theme::Factory.new(@look, part).run(["--output", into, "--quiet", *stage.arguments])

    private def report(store) = store.left_out_files.each { |file, reason| @err.puts "rdoculous: #{@version.label}: leaving out #{file}, which RDoc can't parse: #{reason}" }

    private def publish(store, into) = Copy.new(into).write(@version.read(store.linked_files.to_a))
  end
end
