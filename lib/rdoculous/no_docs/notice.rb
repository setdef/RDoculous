# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class NoDocs
    module Notice
      TEXT = "There are no docs yet."

      def self.blocks = [MarkdownFiles::Nodes.sentence(TEXT)]
    end
  end
end
