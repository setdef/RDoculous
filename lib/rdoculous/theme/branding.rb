# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    class Branding < Data.define(:options, :look)
      def titled(&) = holding(look.brand(options.title), &)

      private def holding(title)
        was = options.title
        options.title = title
        yield
      ensure
        options.title = was
      end
    end
  end
end
