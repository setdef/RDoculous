# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    module TakenName
      TAKEN = %W[index.html index.md llms.txt created.rid #{SharedFiles::BesideTheSite::NAME}].freeze

      def self.broken_by(folders) = folders.slice(*TAKEN).map { |name, gems| "#{gems.first} has the name of #{name}, which RDoculous puts beside the sites" }
    end
  end
end
