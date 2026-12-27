# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    class Exclusion < Data.define(:pattern, :folder)
      # RDoc matches a file's whole path, where a folder above the project can
      # have a name such as tmp.
      def =~(file) = pattern =~ file.delete_prefix(folder)
    end
  end
end
