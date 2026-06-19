# rbs_inline: enabled
# frozen_string_literal: true

require "fileutils"
require "json"

module Moku6
  module Generators
    # Emits a CloudEvents (v1.0, structured JSON mode) validation JSON Schema per
    # action. The CloudEvents `type` maps to the action and `data` carries the
    # definition's metadata (design section 13: CloudEvents conversion).
    class CloudEventsGenerator < BaseGenerator
      SPEC_VERSION = "1.0" #: String

      #: (String dir) -> String
      def write(dir)
        FileUtils.mkdir_p(dir)
        @catalog.sorted.each do |e|
          File.write(File.join(dir, "#{e.action}.json"),
            JSON.pretty_generate(schema_for(e)) + "\n")
        end
        dir
      end

      private

      def schema_for(e)
        {
          "$schema" => "https://json-schema.org/draft/2020-12/schema",
          "title" => "#{e.action} (CloudEvents)",
          "type" => "object",
          "required" => %w[specversion id source type data],
          "properties" => {
            "specversion" => {"const" => SPEC_VERSION},
            "id" => {"type" => "string"},
            "source" => {"type" => "string"},
            "type" => {"const" => e.action},
            "subject" => {"type" => "string"},
            "time" => {"type" => "string", "format" => "date-time"},
            "datacontenttype" => {"const" => "application/json"},
            "data" => EnvelopeSchema.metadata_schema(e)
          }
        }
      end
    end
  end
end
