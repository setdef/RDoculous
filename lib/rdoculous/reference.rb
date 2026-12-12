# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Reference
    def initialize(name:, version:, switcher:, style_sheet: nil, err: $stderr)
      @version = version
      @switcher = switcher
      @options = ["--title", "#{name} #{version.label}", *sheet(style_sheet)]
      @err = err
    end

    def write(site)
      into = File.join(site, @version.folder)
      store = Dir.mktmpdir { document(it, into) }
      report(store)
      publish(store, into)
    end

    private def document(folder, into) = Theme::Factory.new(@switcher).run(arguments(Stage.new(folder:, files: @version.files), into))

    private def report(store) = store.left_out_files.each { |file, reason| @err.puts "rdoculous: #{@version.label}: leaving out #{file}, which RDoc can't parse: #{reason}" }

    private def publish(store, into) = Copy.new(into).write(@version.read(store.linked_files.to_a))

    private def arguments(stage, into) = ["--output", into, "--quiet", *@options, *stage.arguments]

    private def sheet(path) = path ? ["--template-stylesheets", path] : []
  end
end
