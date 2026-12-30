# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    module SharedName
      def self.broken_by(folders) = folders.values.reject(&:one?).map { "#{it.join(' and ')} have one name, and the sites of a set are in folders of their gems' names" }
    end
  end
end
