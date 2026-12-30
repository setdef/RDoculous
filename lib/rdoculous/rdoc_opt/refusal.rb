# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module RDocOpt
    module Refusal
      ENDING = "wrote no site, since an option in #{NAME} ends rdoc before it reads a file, as --help and --version do"

      def self.guard
        yield
      rescue SystemExit
        # RDoc has printed what it had to say.
        raise Error, ENDING
      rescue => error
        raise Error, "RDoc refuses an option in #{NAME}: #{error.message}"
      end
    end
  end
end
