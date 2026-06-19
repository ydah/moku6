# rbs_inline: enabled
# frozen_string_literal: true

require "fileutils"
require "json"

module Moku6
  module Generators
    # Emits a runtime event (envelope) validation JSON Schema per action.
    # write(dir) takes a directory and writes multiple files.
    class JsonSchemaGenerator < BaseGenerator
      #: (String dir) -> String
      def write(dir)
        FileUtils.mkdir_p(dir)
        @catalog.sorted.each do |e|
          File.write(File.join(dir, "#{e.action}.json"),
            JSON.pretty_generate(EnvelopeSchema.for(e)) + "\n")
        end
        dir
      end
    end
  end
end
