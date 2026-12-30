# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class CommittedFile < Data.define(:setting, :head)
    def fault = (Fault.at(setting, complaint) unless head.read([path]).any?)

    private def complaint = "#{setting.name} takes the path of a plain file in #{head.place}, and #{path} isn't one"

    private def path = setting.string
  end
end
