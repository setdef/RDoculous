# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Schema
    class RequiredProperty < Property
      def missing(setting) = setting.properties.key?(key) ? [] : [Fault.at(setting, "#{setting.name} needs a property named #{key}")]
    end
  end
end
