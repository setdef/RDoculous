# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require_relative "site/staged_checkout"

# CI's app job builds RDoculous's site, and RDoculous stops a build at a link
# in a doc comment that leads nowhere, so the gate builds the site too. A
# build reads trunk's files from HEAD, so this task makes a checkout whose
# HEAD has the files about to be committed, and builds it with the RDoculous
# in those files: the task then fails while a link that is staged is broken, and
# passes once its fix is staged. CI's checkout has no tags, so CI builds only
# trunk's docs, and the checkout has none either, whatever tags this
# repository has.
desc "Fail when RDoculous can't build its site from the files about to be committed, as CI's app job builds it"
task :site do
  Dir.mktmpdir("rdoculous-site-") do |folder|
    checkout = StagedCheckout.new(Dir.pwd, File.join(folder, "checkout"))
    checkout.write
    sh checkout.environment, Gem.ruby, File.join(checkout.folder, "exe", "rdoculous"), "build", "--output", File.join(folder, "site"), chdir: checkout.folder
  end
end
