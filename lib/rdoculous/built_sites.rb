# frozen_string_literal: true

module RDoculous
  class BuiltSites
    NAME = "built-sites"

    MARKER = ".rdoculous-site"

    def self.in(folder) = new(RecordFile.new(File.join(folder, NAME)))

    def initialize(record) = @record = record

    def built?(folder) = File.file?(File.join(folder, MARKER)) || @record.read >= SiteListing.new(folder).to_h

    def record(folder)
      add(SiteListing.new(folder).to_h)
    rescue Error => error
      raise Error, "wrote the site to #{folder}, but couldn't record it, so the next build refuses it: #{error.message}"
    end

    private def add(entry) = @record.write(@record.read.merge(entry))
  end
end
