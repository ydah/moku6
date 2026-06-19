# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Generators
    # Emits a Ruby SDK with one typed emitter method per action. Each method
    # builds the canonical envelope and hands it to a configurable sink, so a
    # Rails app can wire it to an outbox (design section 13: Rails SDK).
    class RailsGenerator < BaseGenerator
      #: () -> String
      def render
        out = ["# frozen_string_literal: true", "# #{AUTOGEN_NOTE}", ""]
        out << 'require "securerandom"'
        out << 'require "time"'
        out << ""
        out << "module AuditEvents"
        out.concat(sink_block)
        out << ""
        out << "  module Emitter"
        out << "    module_function"
        @catalog.sorted.each do |e|
          out << ""
          out.concat(emitter_method(e))
        end
        out << "  end"
        out << "end"
        out << ""
        out.join("\n")
      end

      private

      def sink_block
        [
          "  # Assign AuditEvents.sink to an object responding to #call(event_hash),",
          "  # e.g. an outbox writer. Defaults to returning the event unchanged.",
          "  class << self",
          "    attr_writer :sink",
          "",
          "    def sink",
          "      @sink ||= ->(event) { event }",
          "    end",
          "  end"
        ]
      end

      def emitter_method(e)
        required = e.fields.select { |_, f| f["required"] }.keys
        optional = e.fields.reject { |_, f| f["required"] }.keys
        params = ["actor:", "target:"]
        params.concat(required.map { |k| "#{k}:" })
        params.concat(optional.map { |k| "#{k}: nil" })
        params << "occurred_at: Time.now.utc"

        lines = ["    def #{method_name(e)}(#{params.join(", ")})"]
        lines << "      metadata = {#{required.map { |k| "#{k.inspect} => #{k}" }.join(", ")}}"
        optional.each do |k|
          lines << "      metadata[#{k.inspect}] = #{k} unless #{k}.nil?"
        end
        lines << "      event = {"
        lines << '        "event_id" => SecureRandom.uuid,'
        lines << "        \"action\" => #{e.action.inspect},"
        lines << '        "occurred_at" => occurred_at.iso8601,'
        lines << '        "actor" => actor,'
        lines << '        "target" => target,'
        lines << '        "metadata" => metadata,'
        lines << "        \"privacy\" => {\"masked_fields\" => #{masked_fields(e).inspect}},"
        lines << '        "created_at" => Time.now.utc.iso8601'
        lines << "      }"
        lines << "      AuditEvents.sink.call(event)"
        lines << "    end"
        lines
      end

      def method_name(e)
        e.action.split(/[._]/).join("_")
      end

      def masked_fields(e)
        (e.privacy.is_a?(Hash) && e.privacy["masked_fields"]) || []
      end
    end
  end
end
