# frozen_string_literal: true

require "open3"

module RDoculous
  class Git
    class Unavailable < Error; end

    # git translates its messages for the user's locale, and a folder outside
    # every repository is told apart by what git says (Failure).
    ENVIRONMENT = { "LC_ALL" => "C" }.freeze

    def initialize(folder, program: "git")
      @folder = folder
      @program = program
    end

    def run(*arguments, input: "")
      output, error, status = capture(arguments, input)
      raise failure(arguments, error) unless status.success?

      output
    end

    def list(arguments) = run(*arguments).split("\0")

    def blobs(ids) = Blobs.new(run("cat-file", "--batch", input: lines(ids))).to_a

    private def capture(arguments, input)
      Open3.capture3(ENVIRONMENT, @program, "-C", @folder, *arguments, stdin_data: input, binmode: true)
    rescue Errno::ENOENT
      raise Unavailable, "#{@program} isn't on PATH"
    end

    private def failure(arguments, said) = Failure.new(arguments.first, @folder, said).error

    private def lines(ids) = ids.map { "#{it}\n" }.join
  end
end
