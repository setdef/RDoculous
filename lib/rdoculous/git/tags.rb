# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Git
    class Tags < Data.define(:git)
      FOLDER = /^tree (.+)$/

      # What git tag prints follows the user's configuration, which can put
      # several tags on a line. for-each-ref prints what its format asks for.
      def names = git.text(%w[for-each-ref --format=%(refname:lstrip=2) refs/tags]).scrub.split("\n")

      def holding_folder = git.text(["cat-file", "--batch-check=%(objecttype) %(rest)"], input: questions).scan(FOLDER).flatten

      # In a commit, git reads ./ from the folder that it runs in. It answers
      # with what follows the space, which no tag's name can have.
      private def questions = names.map { "refs/tags/#{it}:./ #{it}\n" }.join
    end
  end
end
