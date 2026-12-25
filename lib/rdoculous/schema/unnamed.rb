# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Unnamed < Data.define(:name, :owner)
      def faults(settings) = settings.map { Fault.at(it, "#{owner} has no setting named #{name}") }
    end
  end
end
