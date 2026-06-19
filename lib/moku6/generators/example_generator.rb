# rbs_inline: enabled
# frozen_string_literal: true

require "fileutils"
require "json"

module Moku6
  module Generators
    # Generates a minimal sample event (envelope) satisfying required fields per definition.
    class ExampleGenerator < BaseGenerator
      #: (String dir) -> String
      def write(dir)
        FileUtils.mkdir_p(dir)
        @catalog.sorted.each do |e|
          File.write(File.join(dir, "#{e.action}.json"),
            JSON.pretty_generate(example_for(e)) + "\n")
        end
        dir
      end

      private

      def example_for(e)
        {
          "event_id" => "00000000-0000-0000-0000-000000000000",
          "action" => e.action,
          "occurred_at" => "2026-01-01T00:00:00Z",
          "actor" => actor_sample(e),
          "target" => target_sample(e),
          "metadata" => metadata_sample(e),
          "privacy" => {"masked_fields" => e.privacy&.dig("masked_fields") || []},
          "created_at" => "2026-01-01T00:00:00Z"
        }
      end

      def actor_sample(e)
        type = (e.actor.is_a?(Hash) && e.actor["type"]) || "user"
        {"type" => type, "id" => "actor_1"}
      end

      def target_sample(e)
        type = (e.target.is_a?(Hash) && e.target["type"]) || "target"
        {"type" => type, "id" => "target_1"}
      end

      def metadata_sample(e)
        e.fields.each_with_object({}) do |(name, f), h|
          next unless f["required"]

          h[name] = sample_value(f["type"])
        end
      end

      def sample_value(type)
        case type
        when "integer", "number" then 0
        when "boolean" then false
        when "array" then []
        when "object" then {}
        when "timestamp" then "2026-01-01T00:00:00Z"
        else "example"
        end
      end
    end
  end
end
