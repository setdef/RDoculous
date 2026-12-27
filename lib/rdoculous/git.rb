# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "open3"

module RDoculous
  class Git
    class Unavailable < Error; end

    # Failure matches git's messages, which git translates for the user's
    # locale.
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

    # A tag's name is compared with text of the settings file, which is UTF-8.
    def tags = run("tag", "--list").force_encoding(Encoding::UTF_8).scrub.split("\n")

    def top = place("--show-toplevel")

    def prefix = place("--show-prefix")

    def blobs(ids) = Blobs.new(run("cat-file", "--batch", input: lines(ids))).to_a

    # A path is joined to those of RDoc's pages, which are UTF-8.
    private def place(flag) = run("rev-parse", flag).force_encoding(Encoding::UTF_8).chomp

    private def capture(arguments, input)
      Open3.capture3(ENVIRONMENT, @program, "-C", @folder, *arguments, stdin_data: input, binmode: true)
    rescue Errno::ENOENT
      raise Unavailable, "#{@program} isn't on PATH"
    end

    private def failure(arguments, said) = Failure.new(arguments.first, @folder, said).error

    private def lines(ids) = ids.map { "#{it}\n" }.join
  end
end
