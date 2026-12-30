# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class Childless < Data.define(:name)
      def faults_in(setting) = [Fault.at(setting, "#{name} can't have child nodes")].select { setting.nodes.any? }
    end
  end
end
