# frozen_string_literal: true

require "metanorma-cie"
require "nokogiri"

RSpec.describe Metanorma::Cie::Presentation::XMLConvert do
  subject(:converter) { described_class.new({}) }

  def footnote(attrs)
    Nokogiri::XML(<<~XML).at("//fn")
      <fn id="#{attrs.fetch(:id)}" reference="#{attrs.fetch(:reference)}">text</fn>
    XML
  end

  it "renders document footnote references as superscript numerals without the ISO )" do
    html = converter.fn_ref_label(footnote(id: "fn1", reference: "1"))
    expect(html).to eq('<sup><semx element="autonum" source="fn1">1</semx></sup>')
    expect(html).not_to include("fmt-label-delim")
  end

  it "renders table footnote references without the ISO )" do
    xml = Nokogiri::XML(<<~XML)
      <table><tgroup><tbody><row><entry>
        <fn id="fn2" reference="2">table note</fn>
      </entry></row></tbody></tgroup></table>
    XML
    html = converter.fn_ref_label(xml.at("//fn"))
    expect(html).to eq('<sup><semx element="autonum" source="fn2">2</semx></sup>')
  end
end

RSpec.describe Metanorma::Cie::Presentation::Xref do
  subject(:xref) do
    klass = Class.new do
      class << self
        attr_accessor :bibrender, :i18n
      end
    end
    described_class.new("en", "Latn", klass,
                        Metanorma::Cie::I18n.new("en", "Latn"), {})
  end

  def annex(obligation = nil)
    node = Nokogiri::XML(<<~XML).at("//annex")
      <annex id="AnnexA" obligation="#{obligation}"/>
    XML
    node.remove_attribute("obligation") if obligation.nil?
    node
  end

  def num
    '<semx element="autonum" source="AnnexA">A</semx>'
  end

  it "renders informative annex headings without the ISO obligation tag" do
    html = xref.annex_name_lbl(annex, num)
    fragment = Nokogiri::HTML.fragment(html)
    expect(fragment.text).to include("Annex A")
    expect(html).not_to include("fmt-obligation")
    expect(fragment.text).not_to match(/informative/i)
  end

  it "renders normative annex headings without the ISO obligation tag" do
    html = xref.annex_name_lbl(annex("normative"), num)
    fragment = Nokogiri::HTML.fragment(html)
    expect(fragment.text).to include("Annex A")
    expect(html).not_to include("fmt-obligation")
    expect(fragment.text).not_to match(/normative/i)
  end
end
