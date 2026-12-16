# frozen_string_literal: true

module RDoculous
  module Part
    def label = version.label

    def stage(folder) = Stage.new(folder:, files:, main_page:)

    def title(name) = "#{name} #{label}"

    def place(options) = options.tap { it.place(self) }

    def listing?(path) = sections.lists_file?(path)

    # RDoc wraps every fault in a page in an RDoc::Error, whose message the
    # command line can't report in one line.
    def stopped_by(error) = (cause = error.cause).is_a?(Error) ? Error.new("#{label}: #{cause.message}") : error
  end
end
