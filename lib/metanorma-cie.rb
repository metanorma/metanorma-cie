require "asciidoctor" unless defined? Asciidoctor::Converter
require "pubid/cie"
require "metanorma/iso"
require "metanorma/cie"

module IsoDoc
  autoload :Cie, "isodoc/cie"
end

Metanorma::Cie::Document
Metanorma::Cie::Converter
Metanorma::Cie::Html

if defined? Metanorma::Registry
  Metanorma::Registry.instance.register(Metanorma::Cie::Processor)
end
