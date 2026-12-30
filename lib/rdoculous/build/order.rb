# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Build
    class Order < Data.define(:request, :folder, :output, :console)
      def file(checkout, places) = choice.file(checkout, places)

      def origin(root) = GemSet::Origin.new(root:, config: choice.full_path, output:)

      def enough?(outcomes) = outcomes.public_send(request.enough)

      def output_folder = OutputFolder.new(output)

      def workshop = GemSet::Workshop.new(size: request.jobs, console:)

      private def choice = SettingsFile::Choice.new(path: request.config, folder:)
    end
  end
end
