# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  # Builds the runtime event (envelope) validation JSON Schema from a definition.
  # Shared by JsonSchemaGenerator and ExampleConsistencyRule (see design sections 8 / 12.2).
  module EnvelopeSchema
    TYPE_MAP = {
      "string" => {"type" => "string"},
      "integer" => {"type" => "integer"},
      "number" => {"type" => "number"},
      "boolean" => {"type" => "boolean"},
      "object" => {"type" => "object"},
      "timestamp" => {"type" => "string", "format" => "date-time"}
    }.freeze #: Hash[String, Hash[String, String]]

    module_function

    #: (Event event) -> Hash[String, untyped]
    def for(event)
      {
        "$schema" => "https://json-schema.org/draft/2020-12/schema",
        "title" => event.action,
        "type" => "object",
        "required" => %w[event_id action occurred_at actor target metadata],
        "properties" => {
          "action" => {"const" => event.action},
          "event_id" => {"type" => "string"},
          "occurred_at" => {"type" => "string", "format" => "date-time"},
          "actor" => {"type" => "object"},
          "target" => {"type" => "object"},
          "metadata" => metadata_schema(event)
        }
      }
    end

    # The schema for the `metadata` object (the definition's fields).
    #: (Event event) -> Hash[String, untyped]
    def metadata_schema(event)
      required_meta = event.fields.select { |_, f| f["required"] }.keys
      {
        "type" => "object",
        "required" => required_meta,
        "properties" => event.fields.transform_values { |f| field_type(f) }
      }
    end

    #: (Hash[String, untyped] f) -> Hash[String, untyped]
    def field_type(f)
      return {"type" => "array", "items" => {}} if f["type"] == "array"

      # dup so each occurrence is an independent object (avoids YAML anchors/aliases).
      TYPE_MAP.fetch(f["type"], {"type" => "string"}).dup
    end
  end
end
