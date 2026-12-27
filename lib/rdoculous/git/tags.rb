# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Git
    class Tags < Data.define(:git)
      FOLDER = /^tree (.+)$/

      def names = git.text(%w[tag --list]).scrub.split("\n")

      def holding_folder = git.text(["cat-file", "--batch-check=%(objecttype) %(rest)"], input: questions).scan(FOLDER).flatten

      # In a commit, git reads ./ from the folder that it runs in. It answers
      # with what follows the space, which no tag's name can have.
      private def questions = names.map { "refs/tags/#{it}:./ #{it}\n" }.join
    end
  end
end
