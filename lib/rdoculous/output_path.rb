# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class OutputPath < Data.define(:path, :patience)
    def initialize(path:, patience: Patience::HERE) = super

    def beneath(name) = with(path: File.join(path, name))

    def make_folder = (put { Dir.mkdir(path) } unless folder?)

    def receive(file) = put { File.rename(file, path) }

    def put(&)
      wait_out(&)
    rescue SystemCallError => reason
      raise Refusal.new(path:, reason:).error
    end

    private def wait_out(&)
      patience.outlast(Refusal::TAKEN, &)
    rescue Patience::Spent
      raise Refusal.of_a_taken_file(path)
    end

    private def folder?
      # A link can lead out of the output folder.
      File.directory?(path) && !File.symlink?(path)
    end
  end
end
