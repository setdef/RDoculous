# frozen_string_literal: true

require "rdoc/rdoc"

module RDoculous
  class RDocFolder
    def initialize(path)
      @path = path
      @options = RDoc::Options.new
      @rdoc = RDoc::RDoc.new.tap { it.options = @options }
    end

    def admit
      @rdoc.setup_output_dir(@path, @options.force_update)
    rescue RDoc::Error => error
      raise Refusal.new(error.message).error
    end

    def mark(time) = @rdoc.update_output_dir(@path, time)
  end
end
