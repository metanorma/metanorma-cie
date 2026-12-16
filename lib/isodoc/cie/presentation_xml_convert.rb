require "isodoc"
require "isodoc/iso/presentation_xml_convert"

module IsoDoc
  module Cie
    class PresentationXMLConvert < IsoDoc::Iso::PresentationXMLConvert
      # CIE code listings (used for MATLAB scripts and similar) are not
      # numbered figures; the ISO base labels every sourcecode block as a
      # Figure.
      def source_label(_elem); end

      include Init
    end
  end
end
