# rbs_inline: enabled
# frozen_string_literal: true

require "senko"

module Moku6
  module Rules
    class ExampleConsistencyRule < BaseRule
      #: (Event event) -> Array[Offense]
      def check(event)
        examples = collect_examples(event)
        return [] if examples.empty?

        schemer = Senko.compile(EnvelopeSchema.for(event))
        examples.each_with_index.flat_map do |example, idx|
          result = schemer.validate(example)
          next [] if result.valid?

          result.errors.map do |err|
            h = err.to_h
            location = h["instanceLocation"].to_s
            pointer = location.empty? ? "(root)" : location
            keyword = h["keywordLocation"].to_s.split("/").last
            offense(event, :error,
              "examples[#{idx}] does not match the definition #{pointer}: #{keyword}",
              rule: "example_consistency")
          end
        end
      end

      private

      #: (Event event) -> Array[untyped]
      def collect_examples(event)
        inline = event.examples
        return inline if inline.is_a?(Array) && !inline.empty?

        path = external_path(event)
        return [] unless path && File.exist?(path)

        data = JSON.parse(File.read(path))
        data.is_a?(Array) ? data : [data]
      end

      #: (Event event) -> String?
      def external_path(event)
        return nil unless event.action

        File.join(@config.examples_dir, "#{event.action}.json")
      end
    end
  end
end
