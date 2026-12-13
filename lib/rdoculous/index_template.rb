# frozen_string_literal: true

module RDoculous
  class IndexTemplate < Data.define(:path, :erb)
    DEFAULT = new(path: nil, erb: Template.read("index.html.erb"))

    def self.of(path, text) = new(path:, erb: Template.of(path, text))

    def render(locals)
      erb.result_with_hash(locals)
    rescue StandardError, ScriptError => error
      raise Error, Failure.new(path, error).message
    end
  end
end
