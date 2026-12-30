# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Lifeline < Data.define(:input, :ending)
      # On Windows, Ruby puts another file in the place of standard input while it
      # starts a program, and waits there for a read that is going on. So the line
      # moves to another descriptor first.
      def self.moved(input, ending)
        line = input.dup
        input.reopen(File::NULL)
        new(input: line, ending:)
      end

      # A process that a build starts can be the child of another between them, as
      # a Windows app's Ruby starts the app, so the build can't always end it by
      # its id. It ends by itself when the other end of the input closes, which is
      # also what the system does when the build ends, however it ends.
      def hold
        line = watch
        yield
        line.kill
      end

      private def watch = Thread.new { input.read.then { ending.call } }
    end
  end
end
