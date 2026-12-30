# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class WorkerProcess
      # In the app, only a program of its own runs with its gems, and Fledge sets
      # them up when Ruby gets the program's path first.
      PROGRAM = File.expand_path("../../../exe/rdoculous", __dir__)

      def self.start(folder, program: PROGRAM) = IO.pipe.then { |input, lifeline| new(spawned(folder, program, input), lifeline) }

      def self.spawned(folder, program, input)
        path = folder.path
        # What the process leaves behind when it is stopped goes with the folder.
        spawn({ "TMPDIR" => path }, RbConfig.ruby, program, "build-gem", path, in: input, out: folder.log, err: %i[child out])
      ensure
        input.close
      end

      private_class_method :spawned

      def initialize(pid, lifeline)
        @ending = Process.detach(pid)
        @lifeline = lifeline
      end

      def stop = @lifeline.close

      def wait = @ending.value.tap { stop }
    end
  end
end
