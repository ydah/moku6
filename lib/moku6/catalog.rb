# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  class Catalog
    attr_reader :events #: Array[Event]

    #: (Array[Event] events) -> void
    def initialize(events) = @events = events

    #: () -> Array[String?]
    def actions = events.map(&:action)

    #: () -> Array[Event]
    def sorted = events.sort_by { |e| e.action.to_s }

    #: (String? action) -> Event?
    def find(action) = events.find { |e| e.action == action }

    #: () -> bool
    def empty? = events.empty?
  end
end
