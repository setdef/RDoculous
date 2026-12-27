# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class IndexPaths
    # Some disks ignore case, and a site has the same addresses whichever disk
    # it is built on.
    def self.of(store) = new([*store.all_classes_and_modules, *store.all_files].to_set { it.path.downcase(:fold) })

    def self.plain(folder) = RDoc::TopLevel.new("#{folder}/index").http_url

    def initialize(taken) = @taken = taken

    def of(folder) = moved(folder) || IndexPaths.plain(folder)

    # RDoc writes each dot of a name as an underscore, so no page of its has this
    # path.
    def moved(folder) = IndexPaths.plain(folder).then { it.sub(".html", ".folder.html") if @taken.include?(it.downcase(:fold)) }
  end
end
