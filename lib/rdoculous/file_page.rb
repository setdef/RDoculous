# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class FilePage < Data.define(:file, :store)
    def self.located(current) = current.path.then { (it == Page::MAIN) ? current.http_url : it }

    def path = main? ? Page::MAIN : store.find_text_page(file)&.http_url

    private def main? = store.options.main_page == file
  end
end
