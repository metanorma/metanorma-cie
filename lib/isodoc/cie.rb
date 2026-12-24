# frozen_string_literal: true

module IsoDoc
  module Cie
    autoload :I18n, "isodoc/cie/i18n"
    autoload :Metadata, "isodoc/cie/metadata"
    autoload :Init, "isodoc/cie/init"
    autoload :PresentationXMLConvert, "isodoc/cie/presentation_xml_convert"
    autoload :PdfConvert, "isodoc/cie/pdf_convert"
    autoload :Xref, "isodoc/cie/xref"
    autoload :XrefHost, "isodoc/cie/xref_host"
  end
end
