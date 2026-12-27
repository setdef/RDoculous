# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GivenFiles < Data.define(:settings, :head)
    def style(folder) = settings.style.copied { Copy.new(folder).write(head.read(it)) }

    def version_index = settings.version_index&.then { template(it) } || IndexTemplate::DEFAULT

    private def template(path) = IndexTemplate.of(path, head.read([path]).fetch(path))
  end
end
