# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Generators
    class TypeScriptGenerator < BaseGenerator
      #: () -> String
      def render
        events = @catalog.sorted
        out = ["// #{AUTOGEN_NOTE}", ""]
        out.concat(union_type(events))
        out << ""
        events.each { |e| out.concat(interface(e)) }
        out << "export interface AuditEventMetadataMap {"
        events.each { |e| out << "  \"#{e.action}\": #{iface_name(e)};" }
        out << "}"
        out << ""
        out.join("\n")
      end

      private

      def union_type(events)
        return ["export type AuditAction = never;"] if events.empty?

        lines = ["export type AuditAction ="]
        events.each_with_index do |e, i|
          suffix = (i == events.size - 1) ? ";" : ""
          lines << "  | \"#{e.action}\"#{suffix}"
        end
        lines
      end

      def interface(e)
        lines = ["export interface #{iface_name(e)} {"]
        e.fields.each do |name, f|
          opt = f["required"] ? "" : "?"
          lines << "  #{name}#{opt}: #{ts(f)};"
        end
        lines << "}" << ""
        lines
      end

      def iface_name(e)
        e.action.split(/[._]/).map(&:capitalize).join + "Metadata"
      end

      def ts(f)
        case f["type"]
        when "integer", "number" then "number"
        when "boolean" then "boolean"
        when "array" then "unknown[]"
        when "object" then "Record<string, unknown>"
        else "string"
        end
      end
    end
  end
end
