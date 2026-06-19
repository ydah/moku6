# rbs_inline: enabled
# frozen_string_literal: true

require "fileutils"

module Moku6
  module Generators
    # Emits EventCatalog (eventcatalog.dev) compatible event documents, one per
    # action at <action>/index.md (design section 13: EventCatalog integration).
    class EventCatalogGenerator < BaseGenerator
      #: (String dir) -> String
      def write(dir)
        FileUtils.mkdir_p(dir)
        @catalog.sorted.each do |e|
          event_dir = File.join(dir, e.action.to_s)
          FileUtils.mkdir_p(event_dir)
          File.write(File.join(event_dir, "index.md"), document(e))
        end
        dir
      end

      private

      def document(e)
        out = []
        out << "---"
        out << "id: #{e.action}"
        out << "name: #{e.label}"
        out << "version: #{Moku6::VERSION}"
        out << "summary: #{e.description.to_s.inspect}"
        out << "badges:"
        out << "  - content: #{e.category}"
        out << "    textColor: blue"
        out << "    backgroundColor: blue"
        out << "---"
        out << ""
        out << "<!-- #{AUTOGEN_NOTE} -->"
        out << ""
        out << "## Overview"
        out << ""
        out << e.description.to_s
        out << ""
        unless e.fields.empty?
          out << "## Schema"
          out << ""
          out << "| Field | Type | Required | Description |"
          out << "|---|---|---|---|"
          e.fields.each do |name, f|
            out << "| #{name} | #{f["type"]} | #{f["required"] ? "Yes" : "No"} | #{f["description"]} |"
          end
          out << ""
        end
        out.join("\n")
      end
    end
  end
end
