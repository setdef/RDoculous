# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NoConsole
    def say(_message) = nil

    def end_with(_text) = nil

    def finish = nil

    NONE = new.freeze
  end
end
