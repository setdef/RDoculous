# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class HeadingReference < Data.define(:text)
    # An @ after a # or a : is a part of a method's name, as in #-@.
    LABEL = /[^#:]@(?<label>[^@]+)/

    # A release can't change, so a build stops only at what hardly reads as
    # anything but a heading: a lowercase word can be a branch, and a gem's name
    # or an action's has a version or a commit after it.
    VERSION_OR_COMMIT = /\A(?:v?\d+|(?=\h*\d)\h{7,})(?:-[\w.%-]*)?\z/i
    HEADING = /[[:upper:]]|[\w%.][+-]+[\w%]/

    def labeled? = LABEL.match?(text)

    def lookalike = (text unless heading?)

    private def heading? = HEADING.match?(label) && !VERSION_OR_COMMIT.match?(label)

    private def label = text[LABEL, :label].to_s
  end
end
