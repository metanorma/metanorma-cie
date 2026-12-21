require "isodoc"
require "isodoc/iso/presentation_xml_convert"

module IsoDoc
  module Cie
    class PresentationXMLConvert < IsoDoc::Iso::PresentationXMLConvert
      # CIE code listings (used for MATLAB scripts and similar) are not
      # numbered figures; the ISO base labels every sourcecode block as a
      # Figure.
      def source_label(_elem); end

      # CIE prints the Foreword (with the participant/author list on the
      # following page) before the Contents; the ISO base inserts the
      # Contents clause as the first preface child.
      def toc_title(docxml)
        docxml.at(ns("//preface/clause[@type = 'toc']")) and return
        foreword = docxml.at(ns("//preface/foreword")) or return super
        foreword.next = <<~CLAUSE
          <clause type='toc' #{add_id_text}><fmt-title depth='1'>#{@i18n.table_of_contents}</fmt-title></clause>
        CLAUSE
      end

      # CIE prints footnote references as superscript numerals, without
      # the ISO ")" delimiter.
      def fn_ref_label(fnote)
        "<sup>#{fn_label(fnote)}</sup>"
      end

      # CIE documents do not repeat the title on the first body page.
      def middle_title(_docxml); end

      include Init
    end
  end
end
