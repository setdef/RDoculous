# frozen_string_literal: true

require "tmpdir"

# CI's app job builds RDoculous's site, and RDoculous stops a build at a link
# in a doc comment that leads nowhere, so the gate builds the site too. CI's
# checkout has no tags, so CI builds only trunk's docs. This task builds from
# a clone of HEAD without tags, so that it builds what CI builds, whatever
# tags this repository has. Like every build, it reads trunk's files from
# HEAD, so it checks a change once you commit it.
desc "Fail when RDoculous can't build its site from HEAD, as CI's app job builds it"
task :site do
  Dir.mktmpdir("rdoculous-site-") do |folder|
    checkout = File.join(folder, "checkout")
    sh "git", "-c", "advice.detachedHead=false", "clone", "--quiet", "--no-tags", "--single-branch", Dir.pwd, checkout
    sh Gem.ruby, File.expand_path("exe/rdoculous"), "build", "--output", File.join(folder, "site"), chdir: checkout
  end
end
