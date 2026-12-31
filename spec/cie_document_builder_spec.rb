# frozen_string_literal: true

require "metanorma-cie"

# The CIE document builder over typed Ceradoc CoreModel nodes: the Relaton
# CIE bibliographic record, the foreword from the document preamble, the
# `[heading=...]` section classification, and the CIE boilerplate.
RSpec.describe Metanorma::Cie::Document::Builder do
  let(:source) do
    <<~ADOC
      = Chromaticity Difference Specification for Light Sources
      :docnumber: 001
      :edition: 1
      :copyright-year: 2014
      :published-date: 2014-06
      :language: en
      :title-main-en: Chromaticity Difference Specification for Light Sources
      :title-main-fr:
      :doctype: #{doctype}
      :docstage: 60
      :docsubstage: 60
      :doi: 10.25039/TN.001.2014
      :mn-document-class: cie
      #{extra_attributes}

      [[foreword]]
      .Foreword

      CIE Technical Notes are short technical papers.

      [cols="2,1"]
      |===
      | Ohno, Y. | USA
      |===

      [[clause-1]]
      [heading=clause]
      == Introduction

      Chromaticity difference of light sources.

      [[clause-2]]
      == Recommendation

      Use the CIE (u',v') diagram.
    ADOC
  end
  let(:doctype) { "technical-note" }
  let(:extra_attributes) { "" }
  let(:document) do
    Metanorma::Document::Builder::Source.parse(source, format: :asciidoc)
  end
  let(:attributes) do
    Metanorma::Document::Builder::Attributes.from_document(document)
  end
  let(:converter) do
    Metanorma::Document::Builder::FlavorConverter.for(:cie, attributes)
  end
  let(:root) do
    described_class.build(document,
                          root_class: Metanorma::Cie::Document::Root,
                          converter: converter, node: attributes)
  end

  def foreword
    root.preface.foreword.first
  end

  describe "the CIE bibliographic record" do
    let(:bibdata) { root.bibdata }

    it "builds a Relaton CIE item with the CIE identifier" do
      expect(bibdata).to be_a(Relaton::Cie::ItemData)
      identifier = bibdata.docidentifier.first
      expect(identifier.type).to eq("CIE")
      expect(identifier.content).to eq("CIE TN 001:2014")
      expect(identifier.primary).to be(true)
    end

    it "titles the item in English with the main and title-main forms" do
      titles = bibdata.title
      expect(titles.map(&:type)).to eq(%w[main title-main])
      expect(titles.map(&:language)).to eq(%w[en en])
      expect(titles.first.content)
        .to eq("Chromaticity Difference Specification for Light Sources")
    end

    it "carries the published date, edition, language, status and DOI" do
      expect(bibdata.date.map { |date| [date.type, date.at.to_s] })
        .to eq([["published", "2014-06"]])
      expect(bibdata.edition.content).to eq("1")
      expect(bibdata.language).to eq(["en"])
      expect(bibdata.script).to eq(["Latn"])
      expect(bibdata.status.stage.content).to eq("60")
      expect(bibdata.status.substage.content).to eq("60")
      expect(bibdata.source.first.type).to eq("doi")
      expect(bibdata.source.first.content).to eq("10.25039/TN.001.2014")
    end

    it "names the CIE author, authorizer and publisher organizations" do
      roles = bibdata.contributor.map { |c| c.role.first.type }
      expect(roles).to eq(%w[author authorizer publisher])
      authorizer = bibdata.contributor[1]
      expect(authorizer.role.first.description.first.content).to eq("Agency")
      publisher = bibdata.contributor[2]
      expect(publisher.organization.name.first.content)
        .to eq("International Commission on Illumination")
      expect(publisher.organization.abbreviation.content).to eq("CIE")
      expect(publisher.organization.logo.first.image.mimetype)
        .to eq("image/svg+xml")
      expect(publisher.organization.logo.first.image.src)
        .to end_with("cie-logo.svg")
      expect(bibdata.contributor[0].organization.logo).to be_empty
    end

    it "records the CIE copyright owner with the CIE logo" do
      copyright = bibdata.copyright.first
      expect(copyright.from).to eq("2014")
      owner = copyright.owner.first.organization
      expect(owner.name.first.content)
        .to eq("International Commission on Illumination")
      expect(owner.logo.first.image.mimetype).to eq("image/svg+xml")
    end

    it "builds the CIE extension with doctype, project number and stagename" do
      ext = bibdata.ext
      expect(ext).to be_a(Metanorma::Cie::Document::Builder::Bibdata::Ext)
      expect(ext.doctype.content).to eq("technical-note")
      expect(ext.flavor).to eq("cie")
      expect(ext.structuredidentifier.first.project_number.content)
        .to eq("CIE 001")
      expect(ext.stagename.content).to eq("Technical Note")
    end

    it "serializes the bibliography and its CIE extension" do
      xml = root.to_xml
      expect(xml).to include(
        '<docidentifier type="CIE" primary="true">CIE TN 001:2014</docidentifier>'
      )
      expect(xml).to include("<doctype>technical-note</doctype>")
      expect(xml).to include("<flavor>cie</flavor>")
      expect(xml).to include("<project-number>CIE 001</project-number>")
      expect(xml).to include("<stagename>Technical Note</stagename>")
    end

    context "with the CIE taste's base doctype alias" do
      let(:doctype) { "technical-report" }
      let(:extra_attributes) do
        ":presentation-metadata-doctype-alias: technical-note\n"
      end

      it "reads the CIE doctype from the presentation metadata alias" do
        expect(root.bibdata.ext.doctype.content).to eq("technical-note")
        expect(root.bibdata.ext.stagename.content).to eq("Technical Note")
        expect(root.bibdata.docidentifier.first.content)
          .to eq("CIE TN 001:2014")
      end
    end
  end

  describe "the document front matter" do
    it "builds the preamble paragraphs and table as the foreword" do
      expect(foreword.obligation).to eq("informative")
      expect(foreword.title.text.join).to eq("Foreword")
      expect(foreword.paragraphs.map { |p| p.text.join })
        .to eq(["CIE Technical Notes are short technical papers."])
      expect(foreword.tables.size).to eq(1)
    end

    it "keeps a [heading=clause] Introduction as a body clause" do
      expect(root.preface.introduction).to be_nil
      expect(root.sections.clause.map { |c| c.title.text.join })
        .to eq(["Introduction", "Recommendation"])
    end
  end

  describe "a hoisted bibliography and the preamble" do
    let(:core) { Ceradoc::CoreModel }
    let(:attributes) do
      Metanorma::Document::Builder::Attributes.new(
        "docnumber" => "001", "doctype" => "technical-note",
        "language" => "en", "title-main-en" => "Title",
        "copyright-year" => "2014"
      )
    end
    let(:converter) do
      Metanorma::Document::Builder::FlavorConverter.for(:cie, attributes)
    end
    let(:root) do
      document = core::DocumentElement.new(
        title: "Title",
        children: [
          core::Bibliography.new(id: "references", title: "References",
                                 entries: []),
          core::HeaderElement.new(level: 0, title: "Title"),
          core::ParagraphBlock.new(
            children: [core::TextContent.new(text: "Preamble.")],
          ),
          core::SectionElement.new(
            title: "Scope", level: 1,
            children: [core::ParagraphBlock.new(
              children: [core::TextContent.new(text: "Body.")],
            )],
          ),
        ],
      )
      described_class.build(document,
                            root_class: Metanorma::Cie::Document::Root,
                            converter: converter, node: attributes)
    end

    it "builds the foreword from the preamble and the references" do
      expect(root.preface.foreword.first.paragraphs.first.text.join)
        .to eq("Preamble.")
      expect(root.sections.clause.map { |c| c.title.text.join })
        .to eq(["Scope"])
      expect(root.bibliography.references.map(&:normative)).to eq([false])
    end
  end

  describe "the CIE boilerplate" do
    context "for a technical note" do
      it "prints no organization boilerplate page" do
        expect(root.boilerplate).to be_nil
      end
    end

    context "for a standard" do
      let(:doctype) { "standard" }

      it "builds the CIE copyright statement with the document year" do
        expect(root.boilerplate).not_to be_nil
        xml = root.boilerplate.to_xml
        expect(xml).to include("International Commission on Illumination")
        expect(xml).to include("2014")
      end
    end
  end
end
