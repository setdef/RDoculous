# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocFiles < Data.define(:folder, :options)
    def to_a = rdoc.gather_files(starts).map { folder.relative(it) }

    # RDoc adds the folder of pages to what its command line gives, so a
    # .document file above it has no say in it.
    private def starts = [folder.path, options.pages_in(folder)].compact

    private def rdoc = RDoc::RDoc.new.tap { it.options = options.for_a_choice(folder.path) }
  end
end
