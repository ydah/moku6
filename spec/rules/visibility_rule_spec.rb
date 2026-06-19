# frozen_string_literal: true

RSpec.describe Moku6::Rules::VisibilityRule do
  let(:config) { Moku6::Config.load({}) }

  def event(visibility)
    Moku6::Event.new({"action" => "a.b", "visibility" => visibility}, source_path: "x.yaml")
  end

  it "errors when not explicit (visibility_explicit)" do
    offenses = described_class.new(config).check(event({"customer_visible" => true}))
    expect(offenses.map(&:rule)).to eq(["visibility_explicit"])
    expect(offenses.map(&:severity)).to eq([:error])
  end

  it "warns when both are true (visibility_consistency)" do
    offenses = described_class.new(config).check(
      event({"customer_visible" => true, "internal_only" => true})
    )
    expect(offenses.map(&:rule)).to eq(["visibility_consistency"])
    expect(offenses.map(&:severity)).to eq([:warning])
  end

  it "passes when explicit and not contradictory" do
    offenses = described_class.new(config).check(
      event({"customer_visible" => true, "internal_only" => false})
    )
    expect(offenses).to be_empty
  end
end
