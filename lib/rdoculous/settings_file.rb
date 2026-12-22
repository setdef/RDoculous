# frozen_string_literal: true

module RDoculous
  class SettingsFile
    PATH = ".config/rdoculous/config.kdl"

    def self.in(checkout) = new(File.join(checkout.root, PATH), head: checkout.head)

    def initialize(file, head:, name: PATH, schema: Schema::SETTINGS)
      @file = file
      @head = head
      @name = name
      @schema = schema
    end

    def settings = present? ? read(File.read(@file)) : Settings::DEFAULT

    def present? = File.file?(@file)

    private def read(text)
      document = parse(text)
      faults = faults(document)
      stop(faults, text) unless faults.empty?
      Settings.of(document)
    end

    private def faults(document) = @schema.faults(document).then { it.empty? ? beyond_schema(document) : it }

    # KDL Schema describes a file's shape, so these faults of a file of the
    # right shape are found apart from it.
    private def beyond_schema(document) = [*CommittedFile.faults(document, @head), *Call.faults(document), *OldestVersion.faults(document), *CanonicalRoot.faults(document), *RootClash.faults(document)]

    private def parse(text)
      Ferro::Kdl::KdlDocument.parse(text)
    rescue Ferro::Kdl::KdlError => error
      stop(diagnosed(error), error.input, "#{@name} isn't KDL")
    rescue EncodingError
      stop([], text, "#{@name} isn't UTF-8 text")
    end

    private def diagnosed(error) = error.diagnostics.map { Fault.of(it) }

    private def stop(faults, text, *summary) = raise(Error, [*summary, *faults.map { it.report(@name, text) }].join("\n"))
  end
end
