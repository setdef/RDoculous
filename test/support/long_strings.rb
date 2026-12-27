# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Passes a String of 2 GiB to each gem named in ARGV, or to every gem below, and
# fails when a gem reads its length wrong.
#
# On Windows, Ruby gives a String's length 64 bits, and C's long has 32. A gem
# compiled to read a long there still compiles and loads, and it reads every
# shorter String right. 2**31 is the first length that it reads as a negative
# one, which ends its call, or the process.
#
# The gate runs this file (test/gate/long_strings_test.rb) on the gems that
# Bundler compiled, and CI's app job runs it in the app, on those that Fledge
# compiled. So it uses only Ruby and the gems. Each call copies the String and
# then compares or keeps it, so that it takes about a second.
CALLS = {
  "commonmarker" => lambda do |string|
    require "commonmarker"
    Commonmarker::Node.new(:list, type: :bullet, delimiter: string)
  end,
  "ferro-kdl" => lambda do |string|
    require "ferro/kdl"
    Ferro::Kdl::KdlIdentifier.from(string)
  end,
  "ferro-usage_lib" => lambda do |string|
    require "ferro/usage_lib"
    Ferro::UsageLib::Parse::ParseValue::String.new(string)
  end,
  "selma" => lambda do |string|
    require "selma"
    Selma::Sanitizer.new({ elements: [string] })
  end,
}.freeze

# Ruby has the system zero this memory, so the String is made at once.
long = "\0" * (2 ** 31)

(ARGV.empty? ? CALLS.keys : ARGV).each do |name|
  puts "#{name} reads a String of #{long.bytesize} bytes"
  $stdout.flush
  CALLS.fetch(name).call(long)
end
