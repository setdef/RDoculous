# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"

# The rdoc command, in a process of its own: RDoculous changes RDoc's classes in
# the process that loads it.
module PlainRDoc
  # What rdoc prints on standard output as it writes the docs of +folder+ into
  # +output+.
  def self.write(folder, output, *)
    printed, errors, status = Open3.capture3({ "RDOCOPT" => nil }, Gem.ruby, Gem.bin_path("rdoc", "rdoc"), "--output", output, *, chdir: folder)
    raise "rdoc failed: #{errors}" unless status.success?

    printed
  end
end
