# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Navigation
      attr_reader :run

      def initialize(run, version)
        @run = run
        @version = version
      end

      def contents(prefix, current) = Contents.new(roots:, prefix:, current: current && FilePage.located(current))

      def clashes = MarkdownFiles::Clashes.new(run:, version: @version)

      private def roots = @roots ||= run.text.folders
    end
  end
end
