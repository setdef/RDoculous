# frozen_string_literal: true

module RDoculous
  class RDocFiles
    OPTIONS = ".rdoc_options"

    def initialize(folder)
      @folder = folder
      @options = options
    end

    # Given no files, RDoc gathers those under the root of its options, the
    # folder it read them in.
    def to_a = RDoc::RDoc.new.tap { it.options = @options }.gather_files([])

    # RDoc reads its options from the folder it runs in.
    private def options
      Dir.chdir(@folder) { RDoc::Options.load_options }
    rescue RDoc::Error, Psych::Exception => error
      raise Error, "#{OPTIONS} isn't RDoc's options: #{error.message}"
    end
  end
end
