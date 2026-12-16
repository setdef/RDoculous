# frozen_string_literal: true

module RDoculous
  class SettingsFile
    PATH = ".config/rdoculous/config.kdl"

    def initialize(root, head: GitCheckout.new(root:).head, schema: Schema::SETTINGS)
      @file = File.join(root, PATH)
      @head = head
      @schema = schema
    end

    def settings = File.file?(@file) ? read(File.read(@file)) : Settings::DEFAULT

    private def read(text)
      document = parse(text)
      faults = faults(document)
      stop(faults, text) unless faults.empty?
      Settings.of(document)
    end

    private def faults(document) = @schema.faults(document).then { it.empty? ? [*CommittedFile.faults(document, @head), *Call.faults(document)] : it }

    private def parse(text)
      Ferro::Kdl::KdlDocument.parse(text)
    rescue Ferro::Kdl::KdlError => error
      stop(diagnosed(error), error.input, "#{PATH} isn't KDL")
    rescue EncodingError
      stop([], text, "#{PATH} isn't UTF-8 text")
    end

    private def diagnosed(error) = error.diagnostics.map { Fault.of(it) }

    private def stop(faults, text, *summary) = raise(Error, [*summary, *faults.map { it.report(PATH, text) }].join("\n"))
  end
end
