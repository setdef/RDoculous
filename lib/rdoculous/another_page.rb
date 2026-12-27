# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module AnotherPage
    def on_another_page(path) = dup.tap { it.move_to(path) }

    protected def move_to(path)
      @from_path = path
      # RDoc has warned of each reference that leads nowhere, when it wrote the
      # text's own page.
      @warn_missing_rdoc_ref = false
    end
  end
end
