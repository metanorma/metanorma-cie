require "asciidoctor" unless defined? Asciidoctor::Converter
require "pubid/cie"
require "metanorma/iso"
require "metanorma/cie"
require "metanorma/cie/presentation"

Metanorma::Cie::Document
Metanorma::Cie::Converter
Metanorma::Cie::Html
Metanorma::Cie::TableCellImage

if defined? Metanorma::Registry
  Metanorma::Registry.instance.register(Metanorma::Cie::Processor)
end
