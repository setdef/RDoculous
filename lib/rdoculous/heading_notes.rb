# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module HeadingNotes
    # A name without rdoc-ref: is a link only when RDoc finds it, and then only
    # a heading after it can be wrong. LinkNotes notes those with rdoc-ref:.
    def link(name, *, **options) = super.tap { note_heading(name, it) unless @trying || options[:rdoc_ref] }

    # RDoc asks for links in here to see whether it would write them, and returns
    # the one that it does. A name in code is no link that someone meant.
    def tt_cross_reference(code) = trying { super }

    private def note_heading(name, html) = (note_written(html) if html && HeadingReference.new(text: name).heading?)

    private def trying
      @trying = true
      yield
    ensure
      @trying = false
    end
  end
end
