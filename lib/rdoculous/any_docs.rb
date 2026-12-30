# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module AnyDocs
    # Parsing is much of a build, and RDoc parses every page, so only a version
    # that doesn't open with one is parsed ahead.
    def any_docs?
      # A version without docs has to be remembered too, or it's parsed again.
      return @any_docs if defined?(@any_docs)

      @any_docs = Sources.page?(opener.to_s) || Trial.documents?(self)
    end

    private def opener = main_page.opener(publishable.given(listed))
  end
end
