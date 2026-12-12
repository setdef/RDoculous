# frozen_string_literal: true

require "tempfile"

module RDoculous
  class RDocOutput
    def initialize(folder:, label:, err:)
      @folder = File.join(folder, "")
      @label = label
      @err = err
    end

    # RDoc's warnings reach no object of ours: each prints with +puts+ or
    # Kernel#warn from inside the run, and RDoc's cross-references print theirs
    # on standard output. Both streams are held in one file for the run, so that
    # one stream says them all, in the order RDoc printed them. The file is
    # because Steep takes $stdout and $stderr for an IO, which a StringIO isn't.
    def relay = Tempfile.create("rdoc-output") { |held| hold(held) { yield } }

    private def hold(held)
      stdout, stderr = $stdout, $stderr
      $stdout = $stderr = held
      yield
    ensure
      $stdout, $stderr = stdout, stderr
      say(held)
    end

    private def say(held)
      held.rewind
      held.each_line(chomp: true) { |line| @err.puts "rdoculous: #{@label}: #{line.gsub(@folder, '')}" unless line.empty? }
    end
  end
end
