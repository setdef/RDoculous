# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Reference
    def initialize(look:, version:, err: $stderr, github_markdown: nil)
      @look = look
      @version = version
      @err = err
      @github_markdown = github_markdown
    end

    def write(site) = stores(site).each { publish(it, site) }

    private def stores(site)
      files = @version.files
      docs = render(Docs.of(@version, files), site)
      [docs] + examples(viewer(files, docs), site)
    end

    private def viewer(files, docs) = ExampleViewer.of(@version.label, files, ClassPages.new(docs))

    private def examples(viewer, site) = viewer.empty? ? [] : [render(viewer, site)]

    private def render(part, site) = Dir.mktmpdir { document(part, part.stage(it), into(site, part)) }

    private def into(site, part) = part.into(Pathname(site).join(@version.folder)).to_s

    private def document(part, stage, into) = Theme::Factory.new(@look, part, @github_markdown).run(["--output", into, "--quiet", *stage.arguments])

    private def publish(store, site)
      report(store)
      copy(store, site)
    end

    private def copy(store, site) = Copy.new(File.join(site, @version.folder)).write(linked(store))

    private def linked(store) = @version.read(store.linked_files.to_a)

    private def report(store) = store.left_out_files.each { |file, reason| @err.puts "rdoculous: #{@version.label}: leaving out #{file}, which RDoc can't parse: #{reason}" }
  end
end
