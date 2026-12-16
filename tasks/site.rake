# frozen_string_literal: true

require "tmpdir"
require_relative "site/staged_checkout"

# CI's app job builds RDoculous's site, and RDoculous stops a build at a link
# in a doc comment that leads nowhere, so the gate builds the site too. A
# build reads trunk's files from HEAD, so this task makes a checkout whose
# HEAD has the files about to be committed, and builds it with the RDoculous
# in those files: the commit hook then fails a commit that adds a broken link,
# and passes one that fixes it. CI's checkout has no tags, so CI builds only
# trunk's docs, and the checkout has none either, whatever tags this
# repository has.
desc "Fail when RDoculous can't build its site from the files about to be committed, as CI's app job builds it"
task :site do
  Dir.mktmpdir("rdoculous-site-") do |folder|
    checkout = StagedCheckout.new(Dir.pwd, File.join(folder, "checkout"))
    checkout.write
    # RDoculous records each site it builds in the user's state folder, which
    # etcetera finds by XDG_STATE_HOME, or by APPDATA on Windows, so the build
    # records this one in the temporary folder instead.
    state = File.join(folder, "state")
    sh checkout.environment.merge("XDG_STATE_HOME" => state, "APPDATA" => state), Gem.ruby, File.join(checkout.folder, "exe", "rdoculous"), "build", "--output", File.join(folder, "site"), chdir: checkout.folder
  end
end
