# frozen_string_literal: true

module RDoculous
  class Inclusion < Data.define(:preprocess, :encoding)
    def self.of(file, options, encoding) = new(preprocess: RDoc::Markup::PreProcess.new(file.absolute_name, options.rdoc_include), encoding:)

    def to_proc = -> (name, indent) { preprocess.include_file(name, indent, encoding) }
  end
end
