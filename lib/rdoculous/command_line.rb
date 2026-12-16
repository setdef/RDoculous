# frozen_string_literal: true

module RDoculous
  class CommandLine
    STOPPED = 130

    def initialize(out:, err:, folder:, built_sites:)
      @out = out
      @err = err
      @folder = folder
      @built_sites = built_sites
    end

    def run(arguments)
      return help(arguments) if Help.asked?(arguments)

      act(Request.parse(arguments))
    rescue Error => error
      error.report_to(@err)
    end

    private def help(arguments) = say(Help.page(arguments.first, long: true))

    private def act(request)
      return build(request.output) if request.build?
      return say("rdoculous #{VERSION}") if request.version?

      usage
    end

    private def build(output)
      site(output).build
      0
    rescue Interrupt
      stopped
    end

    private def site(output)
      folder = File.expand_path(output, @folder)
      Site.new(project: project(folder), output: folder, err: @err, built_sites: @built_sites)
    end

    private def project(output)
      checkout = Checkout.at(@folder, output:)
      checkout.announce(@err)
      Project.of(checkout)
    end

    private def say(text)
      @out.puts(text)
      0
    end

    private def stopped
      @err.puts "rdoculous: build stopped"
      STOPPED
    end

    private def usage
      @err.puts(Help.page(nil, long: false))
      2
    end
  end
end
