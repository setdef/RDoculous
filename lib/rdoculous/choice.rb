# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Choice < Data.define(:part, :options)
    # The pages of a run ask its options which files it documents, and which one
    # is the main page.
    def make
      options.place(part)
      files.tap { open_with(it) }
    end

    private def files = version.chosen(part.documented, main_page)

    private def open_with(files) = options.main_page = main_page.opener(files)

    private def main_page = version.main_page.or(*options.main_pages)

    private def version = part.version
  end
end
