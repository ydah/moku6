# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Generators
    REGISTRY = {
      docs: DocsGenerator,
      json_schema: JsonSchemaGenerator,
      typescript: TypeScriptGenerator,
      ruby: RubyGenerator,
      bigquery: BigQueryGenerator,
      cloudevents: CloudEventsGenerator,
      eventcatalog: EventCatalogGenerator,
      openapi: OpenApiGenerator,
      rails: RailsGenerator,
      outbox: OutboxGenerator,
      example: ExampleGenerator
    } #: Hash[Symbol, untyped]

    #: (String | Symbol name, untyped klass) -> untyped
    def self.register(name, klass) = REGISTRY[name.to_sym] = klass

    #: (String | Symbol name, Catalog catalog, Config config) -> untyped
    def self.build(name, catalog, config)
      klass = REGISTRY.fetch(name.to_sym) { raise UsageError, "unknown generator: #{name}" }
      klass.new(catalog, config)
    end
  end
end
