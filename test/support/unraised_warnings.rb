# frozen_string_literal: true

# minitest/error_on_warning turns each Kernel#warn into an exception, which
# leaves a test no way to read what a library warns. Inside +on+, a warning
# goes to standard error as it does when the tests aren't running.
module UnraisedWarnings
  def warn(message, category: nil, **)
    return super unless Thread.current[:unraised_warnings]

    $stderr.write(message)
  end

  def self.on
    Thread.current[:unraised_warnings] = true
    yield
  ensure
    Thread.current[:unraised_warnings] = false
  end
end

Warning.singleton_class.prepend(UnraisedWarnings)
