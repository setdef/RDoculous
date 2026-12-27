# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Stage
    def initialize(folder:, files:, main_page: MainPage::DEFAULT, static: StaticFiles::NONE)
      @folder = folder
      @files = files
      @main_page = main_page
      @static = static
    end

    def command(into) = ["--output", into.to_s, "--force-output", "--quiet", *arguments]

    # RDoc documents each file that its arguments give, and the copy gives only
    # those that it writes, so they come before the static files.
    def arguments = ["--root", @folder, *@main_page.arguments(@files.keys), *Copy.new(@folder).write(@files), *@static.arguments(@folder)]
  end
end
