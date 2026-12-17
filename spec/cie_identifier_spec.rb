# frozen_string_literal: true

require "metanorma-cie"

CIE_TEST_NODE = Struct.new(:attrs) do
  def attr(name)
    value = attrs[name]
    value.nil? ? nil : value.to_s
  end
end

RSpec.describe Metanorma::Cie::Converter do
  subject(:converter) { described_class.new("cie", {}) }

  def identity(attrs)
    converter.cie_identity(CIE_TEST_NODE.new(attrs))
  end

  def node(attrs)
    CIE_TEST_NODE.new(attrs)
  end

  it "uses two-level tables of contents like CIE publications" do
    expect(converter.toc_default)
      .to eq(word_levels: 3, pdf_levels: 2, html_levels: 2)
  end

  it "builds Technical Note identifiers" do
    expect(identity("doctype" => "technical-note", "docnumber" => "001",
                    "copyright-year" => "2014")).to eq("CIE TN 001:2014")
  end

  it "builds Technical Report identifiers" do
    expect(identity("doctype" => "technical-report", "docnumber" => "015",
                    "copyright-year" => "2023")).to eq("CIE 015:2023")
  end

  it "builds International Standard identifiers with language" do
    expect(identity("doctype" => "international-standard",
                    "docnumber" => "017", "copyright-year" => "2020",
                    "language" => "en")).to eq("CIE S 017/E:2020")
  end

  it "uses the CIE French and German language codes" do
    base = { "doctype" => "international-standard", "docnumber" => "017",
             "copyright-year" => "2020" }
    expect(identity(base.merge("language" => "fr")))
      .to eq("CIE S 017/F:2020")
    expect(identity(base.merge("language" => "de")))
      .to eq("CIE S 017/G:2020")
  end

  it "builds Position Statement identifiers" do
    expect(identity("doctype" => "position-statement", "docnumber" => "001",
                    "copyright-year" => "2021")).to eq("CIE PS 001:2021")
  end

  it "builds proceedings identifiers" do
    expect(identity("doctype" => "proceedings", "docnumber" => "051",
                    "copyright-year" => "2025")).to eq("CIE x051:2025")
  end

  it "builds CIE-led ISO co-published identifiers" do
    attrs = { "doctype" => "international-standard", "docnumber" => "11664",
              "partnumber" => "1", "copyright-year" => "2019",
              "language" => "en", "copublisher" => "ISO" }
    expect(identity(attrs)).to eq("CIE ISO 11664-1:2019")
  end

  it "builds identical-to-ISO identifiers" do
    attrs = { "doctype" => "international-standard", "docnumber" => "014",
              "partnumber" => "1", "copyright-year" => "2019",
              "language" => "en", "iso-reference" => "ISO 11664-1:2019" }
    expect(identity(attrs)).to eq("CIE S 014-1/E:2019 (ISO 11664-1:2019)")
  end

  it "builds CIE/IEC dual-published identifiers" do
    attrs = { "doctype" => "international-standard", "docnumber" => "009",
              "copyright-year" => "2002", "iec-identifier" => "IEC 62471:2006" }
    expect(identity(attrs)).to eq("CIE S 009:2002/IEC 62471:2006")
  end

  it "recognizes the generic docidentifier injected by the old CIE taste" do
    raw = CIE_TEST_NODE.new({
      "docnumber" => "017", "copyright-year" => "2020",
      "docidentifier" => "CIE  017:2020",
    })
    expect(converter.cie_taste_docidentifier?(raw)).to be(true)

    template = CIE_TEST_NODE.new({
      "docnumber" => "017", "copyright-year" => "2020",
      "docidentifier" => "CIE {{ doctype_abbr }} {{ docnumeric }}:{{ docyear }}",
    })
    expect(converter.cie_taste_docidentifier?(template)).to be(true)

    explicit = CIE_TEST_NODE.new({
      "docnumber" => "017", "copyright-year" => "2020",
      "docidentifier" => "CIE S 017/E:2020",
    })
    expect(converter.cie_taste_docidentifier?(explicit)).to be(false)
  end
end

RSpec.describe "CIE localized labels" do
  it "ships French and German CIE labels" do
    fr = IsoDoc::Cie::I18n.new("fr", "Latn")
    expect(fr.get.dig("doctype_dict", "technical-note")).to eq("Note technique")
    expect(fr.get["bibliography"]).to eq("Références")
    expect(fr.get["termsdef"]).to eq("Terminologie")

    de = IsoDoc::Cie::I18n.new("de", "Latn")
    expect(de.get.dig("doctype_dict", "technical-note")).to eq("Technische Notiz")
    expect(de.get["bibliography"]).to eq("Literaturverzeichnis")
    expect(de.get["termsdef"]).to eq("Terminologie")
  end
end