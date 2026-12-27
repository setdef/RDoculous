# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Git
    class Unavailable < Error; end

    def initialize(folder, program: "git") = @program = Program.new(program, folder)

    def run(*arguments, input: "") = @program.run(arguments, input)

    def list(arguments) = run(*arguments).split("\0")

    def tags = text(%w[tag --list]).scrub.split("\n")

    def top = text(%w[rev-parse --show-toplevel]).chomp

    def prefix = text(%w[rev-parse --show-prefix]).chomp

    def blobs(ids) = Blobs.new(run("cat-file", "--batch", input: lines(ids))).to_a

    # Names of tags and folders meet the text of the settings file and the paths
    # of RDoc's pages, which are UTF-8.
    private def text(arguments) = run(*arguments).force_encoding(Encoding::UTF_8)

    private def lines(ids) = ids.map { "#{it}\n" }.join
  end
end
