# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module NamedPages
    def find_file_named(name) = super || super(pages_folder.whole(name))

    def find_text_page(name) = super || super(pages_folder.whole(name))

    # A file at the root can have the name already.
    def short_name(file) = pages_folder.short(file.relative_name)&.then { |name| name if find_file_named(name).equal?(file) }

    private def pages_folder = @pages_folder ||= options.part.pages_folder
  end
end
