# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Site
    class Announced < Data.define(:reference, :label, :console)
      def folder = reference.folder

      def write(site)
        console.say "building #{label}"
        reference.write(site)
      end
    end
  end
end
