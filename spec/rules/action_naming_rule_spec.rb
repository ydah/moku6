# frozen_string_literal: true

RSpec.describe Moku6::Rules::ActionNamingRule do
  let(:config) { Moku6::Config.load({}) }

  def event(action)
    Moku6::Event.new({"action" => action}, source_path: "x.yaml")
  end

  it "passes the namespace.verb form" do
    expect(described_class.new(config).check(event("employee.updated"))).to be_empty
  end

  it "errors when it contains uppercase" do
    offenses = described_class.new(config).check(event("BadName"))
    expect(offenses.map(&:severity)).to eq([:error])
  end

  it "errors when there is no dot" do
    offenses = described_class.new(config).check(event("employee"))
    expect(offenses.map(&:severity)).to eq([:error])
  end
end
