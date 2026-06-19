# frozen_string_literal: true

require "optparse"

module Moku6
  class Generate
    # subcommand => [generator name, default output path]
    GENERATORS = {
      "docs" => [:docs, "generated/docs/audit-events.md"],
      "schema" => [:json_schema, "generated/schema"],
      "typescript" => [:typescript, "generated/typescript/audit-events.ts"],
      "ruby" => [:ruby, "generated/ruby/audit_events.rb"],
      "bigquery" => [:bigquery, "generated/bigquery/audit_events.sql"],
      "cloudevents" => [:cloudevents, "generated/cloudevents"],
      "eventcatalog" => [:eventcatalog, "generated/eventcatalog"],
      "openapi" => [:openapi, "generated/openapi/audit-events.yaml"],
      "rails" => [:rails, "generated/rails/audit_events.rb"],
      "outbox" => [:outbox, "generated/outbox"],
      "examples" => [:example, "examples/generated"]
    }.freeze

    ALL = %w[docs schema typescript ruby bigquery examples].freeze

    BANNER = <<~TEXT
      Usage: moku6 generate SUBCOMMAND [options]

      Subcommands:
        docs               Generate Markdown documentation
        schema             Generate runtime JSON Schema
        typescript         Generate TypeScript types
        ruby               Generate Ruby constants
        bigquery           Generate BigQuery DDL
        cloudevents        Generate CloudEvents JSON Schema
        eventcatalog       Generate EventCatalog event docs
        openapi            Generate an OpenAPI 3.1 document
        rails              Generate a Ruby/Rails emitter SDK
        outbox             Generate a sample Rails outbox
        examples           Generate sample events
        all                Generate all artifacts (#{ALL.join(", ")})

      Options:
        --out PATH         Output path
        --catalog DIR      Catalog directory (default: catalog)
        --config FILE      Config file (default: .moku6.yml)
    TEXT

    def start(argv)
      argv = argv.dup
      sub = argv.shift
      case sub
      when nil, "help", "-h", "--help"
        puts BANNER
      when "all"
        options = parse_options(argv, "generate all")
        ALL.each { |name| run(name, options) }
      else
        unless GENERATORS.key?(sub)
          warn "Unknown generate subcommand: #{sub}"
          warn BANNER
          exit 2
        end
        options = parse_options(argv, "generate #{sub}")
        run(sub, options)
      end
    end

    private

    def run(sub, options)
      name, default_out = GENERATORS.fetch(sub)
      config = Config.load(options)
      catalog = Loader.new(config.catalog_dir).load
      out = options[:out] || config.generator_out(name) || default_out
      Generators.build(name, catalog, config).write(out)
      puts "Generated: #{out}"
    rescue Moku6::UsageError => e
      warn "Error: #{e.message}"
      exit 2
    end

    def parse_options(argv, usage)
      options = {}
      parser = OptionParser.new
      parser.banner = "Usage: moku6 #{usage} [options]"
      parser.on("--out PATH", "Output path") { |v| options[:out] = v }
      parser.on("--catalog DIR", "Catalog directory (default: catalog)") { |v| options[:catalog] = v }
      parser.on("--config FILE", "Config file (default: .moku6.yml)") { |v| options[:config] = v }
      parser.parse(argv)
      options
    rescue OptionParser::ParseError => e
      warn "Error: #{e.message}"
      exit 2
    end
  end
end
