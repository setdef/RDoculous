# frozen_string_literal: true

module RDoculous
  class Fault < Data.define(:span, :message)
    def self.at(part, message) = new(span: part.span, message:)

    def self.of(diagnostic) = new(span: diagnostic.span, message: diagnostic.to_s)

    def place = span.begin

    def report(path, text) = "#{path}:#{line(text)}: #{message}"

    private def line(text) = before(text).count("\n") + 1

    private def before(text) = text.byteslice(0, place).to_s
  end
end
