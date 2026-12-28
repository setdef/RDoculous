# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Docs < Data.define(:version, :documented)
    include Part

    def initialize(version:, documented: NoFile) = super
  end
end
