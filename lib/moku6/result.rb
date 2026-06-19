# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  class Result
    attr_reader :offenses #: Array[Offense]

    #: (Array[Offense] offenses) -> void
    def initialize(offenses) = @offenses = offenses

    #: () -> Array[Offense]
    def errors = offenses.select { |o| o.severity == :error }

    #: () -> Array[Offense]
    def warnings = offenses.select { |o| o.severity == :warning }

    #: () -> bool
    def errors? = errors.any?

    #: () -> bool
    def empty? = offenses.empty?
  end
end
