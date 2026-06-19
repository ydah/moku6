# frozen_string_literal: true

require "optparse"

module Moku6
  class CLI
    BANNER = <<~TEXT
      Usage: moku6 COMMAND [options]

      Commands:
        version            Show the version
        init               Generate a catalog scaffold
        lint               Lint audit event definitions
        diff OLD NEW       Detect breaking changes between two catalog directories
        generate SUB       Generate output artifacts (see: moku6 generate --help)

      Global options:
        --catalog DIR      Catalog directory (default: catalog)
        --config FILE      Config file (default: .moku6.yml)
    TEXT

    def self.start(argv) = new.start(argv)

    def start(argv)
      argv = Array(argv).dup
      command = argv.shift
      case command
      when "version" then cmd_version
      when "init" then cmd_init(argv)
      when "lint" then cmd_lint(argv)
      when "diff" then cmd_diff(argv)
      when "generate" then Generate.new.start(argv)
      when nil, "help", "-h", "--help" then puts BANNER
      else
        warn "Unknown command: #{command}"
        warn BANNER
        exit 2
      end
    end

    private

    def cmd_version
      puts "moku6 #{Moku6::VERSION}"
    end

    def cmd_init(argv)
      options = {}
      parse(argv, "init") { |o| global_options(o, options) }
      Initializer.new(options).run
    end

    def cmd_lint(argv)
      options = {format: "text"}
      parse(argv, "lint [options]") do |o|
        global_options(o, options)
        o.on("--format FORMAT", %w[text json], "Output format (text, json)") { |v| options[:format] = v }
        o.on("--strict", "Treat warnings as errors (exit 1)") { options[:strict] = true }
      end
      config = Config.load(options)
      catalog = Loader.new(config.catalog_dir).load
      if catalog.empty?
        warn "Warning: no event definitions found in catalog: #{config.catalog_dir}"
      end
      result = Linter.new(catalog, config).run
      Reporter.for(options[:format]).report(result)
      failed = result.errors? || (config.strict? && result.warnings.any?)
      exit(failed ? 1 : 0)
    rescue Moku6::UsageError => e
      warn "Error: #{e.message}"
      exit 2
    end

    def cmd_diff(argv)
      options = {format: "text"}
      rest = parse(argv, "diff OLD NEW [options]") do |o|
        global_options(o, options)
        o.on("--format FORMAT", %w[text json markdown], "Output format (text, json, markdown)") { |v| options[:format] = v }
        o.on("--out PATH", "Write the report to a file instead of stdout") { |v| options[:out] = v }
      end
      old_dir, new_dir = rest
      unless old_dir && new_dir
        warn "Error: diff requires OLD and NEW catalog directories"
        exit 2
      end
      old_catalog = Loader.new(old_dir).load
      new_catalog = Loader.new(new_dir).load
      result = Differ.new(old_catalog, new_catalog).run
      if options[:out] && options[:format] == "markdown"
        require "fileutils"
        FileUtils.mkdir_p(File.dirname(options[:out]))
        File.write(options[:out], Reporter::Markdown.render(result))
        puts "Wrote report: #{options[:out]}"
      else
        Reporter.for(options[:format]).report(result)
      end
      exit(result.errors? ? 1 : 0)
    rescue Moku6::UsageError => e
      warn "Error: #{e.message}"
      exit 2
    end

    def global_options(o, options)
      o.on("--catalog DIR", "Catalog directory (default: catalog)") { |v| options[:catalog] = v }
      o.on("--config FILE", "Config file (default: .moku6.yml)") { |v| options[:config] = v }
    end

    def parse(argv, usage)
      parser = OptionParser.new
      parser.banner = "Usage: moku6 #{usage}"
      yield parser
      parser.parse(argv)
    rescue OptionParser::ParseError => e
      warn "Error: #{e.message}"
      exit 2
    end
  end
end
