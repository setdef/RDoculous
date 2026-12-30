# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module RDocOpt
    module SetAside
      HTML = RDocOptions::SetAside.new(followed: "aliki", reason: "a site's pages are in HTML")

      WRITTEN = RDocOptions::SetAside.new(followed: false, reason: "a build writes a site")

      # The options that have RDoc do something other than write a site, with the
      # method that says whether a run has each.
      OF_ANOTHER_OUTPUT = { "--pipe" => :pipe, "--dry-run" => :dry_run, "--coverage-report" => :coverage_report, "--server" => :server_port, "--write-options" => :writes_options? }.freeze

      # What gave a run ri's generator, by the folder that it left to write in.
      FLAGS_OF_RI = { nil => "--format ri", RDoc::RI::Paths.site_dir => "--ri-site" }.freeze

      def self.of(options) = [generator(options), encoding(options), *other_outputs(options)].compact

      def self.generator(options)
        name = options.generator_name
        return HTML.note(name, "#{flag_of_ri(options)} in #{NAME}") if name == "ri"

        RDocOptions::SetAside::THEME.note(name, "--format #{name} in #{NAME}")
      end

      def self.flag_of_ri(options) = FLAGS_OF_RI.fetch(options.op_dir) { "--ri" }

      def self.encoding(options)
        name = options.encoding.to_s
        RDocOptions::SetAside::ENCODING.note(name, "--encoding #{name} in #{NAME}")
      end

      def self.other_outputs(options) = OF_ANOTHER_OUTPUT.map { |flag, reader| WRITTEN.note(options.public_send(reader), "#{flag} in #{NAME}") }

      private_class_method :generator, :flag_of_ri, :encoding, :other_outputs
    end
  end
end
