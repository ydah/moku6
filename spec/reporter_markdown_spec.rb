# frozen_string_literal: true

RSpec.describe Moku6::Reporter::Markdown do
  def result(offenses)
    Moku6::Result.new(offenses)
  end

  def offense(severity, rule)
    Moku6::Offense.new(rule: rule, severity: severity, action: "a.b",
      file: "a.b.yaml", message: "something happened")
  end

  it "renders a clean report when empty" do
    md = described_class.render(result([]))
    expect(md).to include("No issues detected. ✅")
  end

  it "groups errors and warnings with a summary" do
    md = described_class.render(result([offense(:error, "x"), offense(:warning, "y")]))
    expect(md).to include("**1 error, 1 warning** detected.")
    expect(md).to include("## ❌ Errors")
    expect(md).to include("## ⚠️ Warnings")
    expect(md).to include("- `a.b` — something happened (`a.b.yaml`)")
  end
end
