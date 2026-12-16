require "isodoc"
require "metanorma-iso"

module IsoDoc
  module Cie
    class Metadata < IsoDoc::Iso::Metadata
      def docid(isoxml, _out)
        dn = isoxml.at(ns("//bibdata/docidentifier[@type = 'CIE']")) ||
          isoxml.at(ns("//bibdata/docidentifier[@primary = 'true']"))
        set(:docnumber, dn&.text)
      end
    end
  end
end
