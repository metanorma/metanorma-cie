# frozen_string_literal: true

require "kaleidl"

RSpec.describe "the CIE LADL label style profile" do
  let(:path) do
    File.expand_path("../lib/metanorma/cie/label_style.lml", __dir__)
  end

  it "loads through Kaleidl.load_profile" do
    profile = Kaleidl.load_profile(path).to_h
    style = profile["instances"].find { |i| i["type"] == "LabelStyle" }
    expect(style["properties"]["name"]).to eq("CIE Label Style")
    expect(Array(style["properties"]["labellers"])).not_to be_empty
  end

  it "labels a document tree" do
    tree = Kaleidl::ContentElement.new(
      id: "doc", type: "document", label_context: "DocumentContext",
      children: [
        Kaleidl::ContentElement.new(
          id: "c1", type: "clause", label_context: "ClauseContext",
          children: [Kaleidl::ContentElement.new(
            id: "c1s1", type: "subclause", children: []
          )]
        ),
        Kaleidl::ContentElement.new(
          id: "a1", type: "annex", label_context: "AnnexContext",
          children: []
        ),
      ]
    )
    result = Kaleidl::Engine.new(Kaleidl.load_profile(path)).label(tree)
    expect(result.labels_by_element_id["c1"]).to be_a(Kaleidl::Label)
    expect(result.labels_by_element_id["c1"].value).to eq("Clause 1")
    expect(result.labels_by_element_id["c1s1"].value).to eq("1.1")
    expect(result.labels_by_element_id["a1"].value).to eq("Annex A")
  end
end
