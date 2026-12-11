# frozen_string_literal: true

require "open3"

module RDoculous
  class Git
    def initialize(folder) = @folder = folder

    def run(*arguments, input: "")
      command = ["git", "-C", @folder, *arguments]
      output, error, status = Open3.capture3(*command, stdin_data: input, binmode: true)
      raise Error, "git #{arguments.first} failed in #{@folder}: #{error.strip}" unless status.success?

      output
    end

    def list(arguments) = run(*arguments).split("\0")

    def blobs(ids) = Blobs.new(run("cat-file", "--batch", input: lines(ids))).to_a

    private def lines(ids) = ids.map { "#{it}\n" }.join
  end
end
