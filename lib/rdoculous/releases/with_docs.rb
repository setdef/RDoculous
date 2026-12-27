# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Releases
    class WithDocs < Data.define(:places, :made, :omissions)
      def among(names)
        releases = placed(names)
        bare, = releases.find { |_tag, release| !release.any_docs? }
        bare ? without(bare, names) : releases.values
      end

      private def placed(names) = places.of(names).to_h { |tag, folder| [tag, made.of(tag, folder)] }

      # Another release takes the folder of one without docs.
      private def without(bare, names)
        omissions.without_docs(bare)
        among(names - [bare.name])
      end
    end
  end
end
