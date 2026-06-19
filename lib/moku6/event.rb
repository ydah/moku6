# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  class Event
    attr_reader :data #: Hash[String, untyped]
    attr_reader :source_path #: String

    #: (Hash[String, untyped]? data, source_path: String) -> void
    def initialize(data, source_path:)
      @data = data || {}
      @source_path = source_path
    end

    #: () -> String?
    def action = data["action"]

    #: () -> String?
    def label = data["label"]

    #: () -> String?
    def description = data["description"]

    #: () -> String?
    def category = data["category"]

    #: () -> bool
    def required? = !!data["required"]

    #: () -> untyped
    def actor = data["actor"]

    #: () -> untyped
    def target = data["target"]

    #: () -> Hash[String, untyped]
    def fields = data["fields"] || {}

    #: () -> untyped
    def privacy = data["privacy"]

    #: () -> untyped
    def visibility = data["visibility"]

    #: () -> untyped
    def retention = data["retention"]

    #: () -> Array[untyped]
    def examples = data["examples"] || []

    #: () -> Hash[String, untyped]
    def to_h = data
  end
end
