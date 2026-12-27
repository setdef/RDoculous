# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module AtRevision
    def listed = revision.listed

    def documented = @documented ||= revision.documented(rdoc_options).to_set

    def doubtful = revision.doubtful

    def read(paths) = revision.read(paths)

    def hosting = revision.hosting

    def surroundings = revision.surroundings

    def rdoc_options = revision.rdoc_options
  end
end
