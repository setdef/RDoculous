# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FileUrl < Data.define(:text, :folder)
    NO_PATH = Regexp.union(Url::ELSEWHERE, /\A(?:[?#]|\z)/)

    def from_root = from_folder? ? "/#{folder}/#{text}" : text

    private def from_folder? = folder != "." && !NO_PATH.match?(text)
  end
end
