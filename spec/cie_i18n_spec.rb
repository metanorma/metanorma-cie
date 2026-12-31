# frozen_string_literal: true

require "metanorma-cie"

RSpec.describe Metanorma::Cie::I18n do
  def labels(lang)
    described_class.new(lang, "Latn").get
  end

  it "ships CIE English labels" do
    en = labels("en")
    expect(en["table_of_contents"]).to eq("Contents")
    expect(en["bibliography"]).to eq("References")
    expect(en["formula"]).to eq("Equation")
    expect(en["annex"]).to eq("Annex")
    expect(en.dig("doctype_dict", "technical-note")).to eq("Technical Note")
    expect(en.dig("stage_dict", "40", "technical-note"))
      .to eq("Draft Technical Note")
  end

  it "ships CIE French labels" do
    fr = labels("fr")
    expect(fr["table_of_contents"]).to eq("Sommaire")
    expect(fr["bibliography"]).to eq("Références")
    expect(fr["termsdef"]).to eq("Terminologie")
    expect(fr["formula"]).to eq("Équation")
    expect(fr["annex"]).to eq("Annexe")
    expect(fr["clause"]).to eq("Article")
    expect(fr.dig("doctype_dict", "technical-note")).to eq("Note technique")
    expect(fr.dig("doctype_dict", "technical-report"))
      .to eq("Rapport technique")
    expect(fr.dig("doctype_dict", "international-standard"))
      .to eq("Norme internationale")
    expect(fr.dig("doctype_dict", "position-statement"))
      .to eq("Déclaration de position")
    expect(fr.dig("stage_dict", "40", "technical-note"))
      .to eq("Projet de note technique")
    expect(fr.dig("stage_dict", "60", "technical-note"))
      .to eq("Note technique")
  end

  it "ships CIE German labels" do
    de = labels("de")
    expect(de["table_of_contents"]).to eq("Inhalt")
    expect(de["bibliography"]).to eq("Literaturverzeichnis")
    expect(de["termsdef"]).to eq("Terminologie")
    expect(de["formula"]).to eq("Gleichung")
    expect(de["annex"]).to eq("Anhang")
    expect(de["clause"]).to eq("Klausel")
    expect(de.dig("doctype_dict", "technical-note")).to eq("Technische Notiz")
    expect(de.dig("doctype_dict", "technical-report"))
      .to eq("Technischer Bericht")
    expect(de.dig("doctype_dict", "international-standard"))
      .to eq("Internationale Norm")
    expect(de.dig("doctype_dict", "position-statement"))
      .to eq("Positionspapier")
    expect(de.dig("stage_dict", "40", "technical-note"))
      .to eq("Entwurf einer technischen Notiz")
    expect(de.dig("stage_dict", "60", "technical-note"))
      .to eq("Technische Notiz")
  end
end

RSpec.describe "CIE HTML i18n overlay" do
  it "resolves the CIE dictionary file for each supported language" do
    %w(en fr de).each do |lang|
      path = Metanorma::Cie.i18nyaml_path(lang)
      expect(File.file?(path)).to be(true)
      expect(path).to end_with("i18n-#{lang}.yaml")
    end
  end

  it "falls back to English for an unsupported language" do
    expect(Metanorma::Cie.i18nyaml_path("es")).to end_with("i18n-en.yaml")
  end
end
