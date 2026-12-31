# frozen_string_literal: true

module Metanorma
  module Cie
    module Presentation
      autoload :Metadata, "metanorma/cie/presentation/metadata"
      autoload :Init, "metanorma/cie/presentation/init"
      autoload :XMLConvert,
               "metanorma/cie/presentation/presentation_xml_convert"
      autoload :Xref, "metanorma/cie/presentation/xref"
      autoload :XrefHost, "metanorma/cie/presentation/xref_host"
    end
    autoload :I18n, "metanorma/cie/i18n"
    autoload :PdfConvert, "metanorma/cie/pdf_convert"
  end
end
