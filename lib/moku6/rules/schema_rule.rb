# rbs_inline: enabled
# frozen_string_literal: true

require "senko"

module Moku6
  module Rules
    class SchemaRule < BaseRule
      SCHEMA_PATH = File.expand_path("../../../schemas/audit-event.schema.json", __dir__.to_s) #: String

      #: () -> untyped
      def self.schemer
        @schemer ||= Senko.compile(JSON.parse(File.read(SCHEMA_PATH)))
      end

      #: (Event event) -> Array[Offense]
      def check(event)
        result = self.class.schemer.validate(event.to_h)
        return [] if result.valid?

        result.errors.map do |err|
          h = err.to_h
          location = h["instanceLocation"].to_s
          pointer = location.empty? ? "(root)" : location
          keyword = h["keywordLocation"].to_s.split("/").last
          offense(event, :error, "schema violation #{pointer}: #{keyword} (#{h["error"] || "invalid"})")
        end
      end
    end
  end
end
