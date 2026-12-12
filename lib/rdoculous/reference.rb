# frozen_string_literal: true

require "tmpdir"

module RDoculous
  class Reference
    def initialize(name:, version:, switcher:, style_sheets:, err: $stderr)
      @version = version
      @switcher = switcher
      @options = ["--title", "#{name} #{version.label}", *style_sheets.flat_map { ["--template-stylesheets", it] }]
      @err = err
    end

    def write(site)
      into = File.join(site, @version.folder)
      store = Dir.mktmpdir { document(it, into) }
      report(store)
      publish(store, into)
    end

    private def document(folder, into) = Theme::Factory.new(@switcher).run(arguments(stage(folder), into))

    private def stage(folder) = Stage.new(folder:, files: @version.files, main_page: @version.main_page)

    private def report(store) = store.left_out_files.each { |file, reason| @err.puts "rdoculous: #{@version.label}: leaving out #{file}, which RDoc can't parse: #{reason}" }

    private def publish(store, into) = Copy.new(into).write(@version.read(store.linked_files.to_a))

    private def arguments(stage, into) = ["--output", into, "--quiet", *@options, *stage.arguments]
  end
end
