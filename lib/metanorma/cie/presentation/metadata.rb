require "metanorma/presentation"
require "metanorma-iso"

module Metanorma
  module Cie
    module Presentation
    class Metadata < Metanorma::Iso::Presentation::Metadata
      def docid(isoxml, _out)
        dn = isoxml.at(ns("//bibdata/docidentifier[@type = 'CIE']")) ||
          isoxml.at(ns("//bibdata/docidentifier[@primary = 'true']"))
        set(:docnumber, dn&.text)
      end
    end
  end
end
end
