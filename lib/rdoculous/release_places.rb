# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ReleasePlaces < Data.define(:selection, :latest_folder, :trunk)
    def of(names) = placed(highest_first(names))

    def lost(names, kept) = of(names).keys - of(kept).keys

    private def highest_first(names) = selection.admitted(names).sort_by(&:ordering).reverse

    # A higher prerelease can have the folder of the latest release's series.
    private def placed(tags) = latest(tags).merge(selection.folders(tags)).slice(*tags)

    private def latest(tags) = latest_first(tags).first(1).to_h { [it, latest_folder] }

    # A prerelease is the latest version only when neither a release nor trunk
    # can be.
    private def latest_first(tags)
      releases = tags.reject(&:prerelease?)
      (releases.any? || trunk.any_docs?) ? releases : tags
    end
  end
end
