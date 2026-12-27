# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class HeadingReference < Data.define(:text)
    # An @ after a # or a : is a part of a method's name, as in #-@.
    LABEL = /[^#:]@(?<label>[^@]+)/

    # A release can't change, so a build stops only at what the person who typed
    # it meant as a link: a heading with a capital or a +. A lowercase word, with
    # hyphens or without, can be a branch.
    HEADING = /[[:upper:]]|\+/

    # A name for a point in a project's history can have a capital or a + too.
    REVISION = /\A(?:
      HEAD(?:[~^]\d*)*
      | \d{4}-\d\d-\d\d(?:T[\d:.]+(?:Z|[+-][\d:]+)?)?          # a date
      | (?i:v?\d+(?:\.\w+)*(?:-[\w.%-]*)?)                      # a version
      | (?i:v?\d+\.\d+\.\d+(?:-[\w.-]*)?)\+[[:lower:]\d.-]+      # with build metadata
      | (?i:(?=\h*\d)\h{7,}(?:-[\w.%-]*)?)                       # a commit
    )\z/x

    def labeled? = LABEL.match?(text)

    def lookalike = (text unless heading?)

    private def heading? = HEADING.match?(label) && !REVISION.match?(label)

    private def label = text[LABEL, :label].to_s
  end
end
