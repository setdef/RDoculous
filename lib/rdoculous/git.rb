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

    # Names of tags and folders meet the text of the settings file and the paths
    # of RDoc's pages, which are UTF-8.
    def text(arguments, input: "") = run(*arguments, input:).force_encoding(Encoding::UTF_8)

    def list(arguments) = Items.new(run(*arguments)).to_a

    def top = text(%w[rev-parse --show-toplevel]).chomp

    def prefix = text(%w[rev-parse --show-prefix]).chomp

    def blobs(ids) = ids.empty? ? [] : Blobs.new(run("cat-file", "--batch", input: lines(ids))).to_a

    private def lines(ids) = ids.map { "#{it}\n" }.join
  end
end
