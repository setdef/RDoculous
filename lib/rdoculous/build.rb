# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Build < Data.define(:request, :folder, :console)
    def run
      checkout = Checkout.at(folder, output:)
      checkout.announce(console)
      build(checkout)
    end

    private def build(checkout)
      quiet = RDocOpt.quiet?(checkout.root)
      write(site(checkout))
      console.finish unless quiet
    end

    private def write(site)
      site.build
      console.say "wrote the site to #{output}"
    end

    private def site(checkout) = Site.new(project: Project.of(checkout, settings_file(checkout)), output: OutputFolder.new(output), console:)

    private def output = File.expand_path(request.output, folder)

    private def settings_file(checkout) = SettingsFile::Choice.new(path: request.config, folder:).file(checkout)
  end
end
