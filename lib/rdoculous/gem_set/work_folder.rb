# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class WorkFolder < Data.define(:path)
      def self.in(folder, number) = new(path: File.join(folder, number.to_s)).tap { Dir.mkdir(it.path) }

      def job = JsonFile.new(path: file("job.json"))

      def report = JsonFile.new(path: file("report.json"))

      def log = file("log.txt")

      def lines = File.read(log, encoding: Encoding::UTF_8).scrub.lines(chomp: true)

      private def file(name) = File.join(path, name)
    end
  end
end
