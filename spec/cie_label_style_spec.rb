# frozen_string_literal: true

require "kaleidl"

RSpec.describe "the CIE LADL label style profile" do
  let(:path) do
    File.expand_path("../lib/metanorma/cie/label_style.lml", __dir__)
  end

  it "loads through Kaleidl.load_profile" do
    profile = Kaleidl.load_profile(path)
    style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
    expect(style["properties"]["name"]).to eq("CIE Label Style")
    expect(style["properties"]["labellers"]).not_to be_empty
  end

  it "labels a document tree" do
    tree = {
      "id" => "doc", "type" => "document", "context" => "DocumentContext",
      "children" => [
        { "id" => "c1", "type" => "clause", "context" => "ClauseContext",
          "children" => [{ "id" => "c1s1", "type" => "subclause",
                           "children" => [] }] },
        { "id" => "a1", "type" => "annex", "context" => "AnnexContext",
          "children" => [] },
      ]
    }
    result = Kaleidl::Engine.new(Kaleidl.load_profile(path)).label(tree)
    expect(result.labels_by_element_id["c1"]).to be_a(Kaleidl::Label)
    expect(result.labels_by_element_id["a1"].value).to be_a(String)
  end
end
