# rbs_inline: enabled
# frozen_string_literal: true

require "fileutils"

module Moku6
  module Generators
    class DocsGenerator < BaseGenerator
      #: () -> String
      def render
        lines = ["# Audit Events", "", summary_table, ""]
        @catalog.sorted.each { |e| lines.concat(detail(e)) }
        lines.join("\n")
      end

      private

      def summary_table
        rows = @catalog.sorted.map do |e|
          [
            "`#{e.action}`", e.label,
            yn(e.required?),
            yn(e.visibility&.dig("customer_visible")),
            (e.privacy&.dig("contains_personal_data") ? "Yes" : "No"),
            "#{e.retention&.dig("years")} years"
          ]
        end
        header = "| Event | Label | Required | Customer visible | Personal data | Retention |"
        sep = "|---|---|---|---|---|---|"
        ([header, sep] + rows.map { |r| "| #{r.join(" | ")} |" }).join("\n")
      end

      def detail(e)
        out = ["## #{e.action} — #{e.label}", "", e.description.to_s, ""]
        unless e.fields.empty?
          out << "| Field | Type | Required | Description |"
          out << "|---|---|---|---|"
          e.fields.each do |name, f|
            out << "| #{name} | #{f["type"]} | #{yn(f["required"])} | #{f["description"]} |"
          end
          out << ""
        end
        out
      end

      def yn(v) = v ? "Yes" : "No"
    end
  end
end
