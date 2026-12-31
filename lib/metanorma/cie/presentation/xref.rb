require "metanorma/iso/presentation/xref"

module Metanorma
  module Cie
    module Presentation
    class Xref < Metanorma::Iso::Presentation::Xref
      # CIE prints annex headings as "Annex A" and the title, without the
      # ISO "(informative)" / "(normative)" obligation tag.
      def annex_name_lbl(clause, num)
        super.sub(%r{<span class=['"]fmt-obligation['"]>[^<]*</span>}, "")
      end

      # ISO numbers every sourcecode block as a figure. CIE uses code
      # listings as unnumbered code snippets (MATLAB, etc.), so exclude
      # them from the figure sequence.
      FIGURE_NO_CLASS = <<~XPATH.freeze
        .//figure[not(@class)] | .//figure[@class = 'pseudocode']
      XPATH

      def sequential_figure_names(clause, container: false)
        j = 0
        clause.xpath(ns(self.class::FIGURE_NO_CLASS)).noblank
          .each_with_object(Metanorma::Presentation::XrefGen::Counter.new) do |t, c|
            j = subfigure_increment(j, c, t)
            sublabel = subfigure_label(j)
            figure_anchor(t, sublabel, c.print, "figure", container: container)
          end
        sequential_figure_class_names(clause, container: container)
      end

      def hierarchical_figure_names(clause, num)
        c = Metanorma::Presentation::XrefGen::Counter.new
        j = 0
        clause.xpath(ns(self.class::FIGURE_NO_CLASS)).noblank.each do |t|
          j = subfigure_increment(j, c, t)
          sublabel = subfigure_label(j)
          figure_anchor(t, sublabel, hiersemx(clause, num, c, t), "figure")
        end
        hierarchical_figure_class_names(clause, num)
      end

      # CIE numbers tables sequentially through the document, including
      # tables in annexes (TN 010 Annex A's table is "Table 1", not
      # "Table A.1").
      def hierarchical_table_names(clause, _num)
        offset = cie_table_offset(clause)
        clause.xpath(ns(".//table[not(@unnumbered = 'true')]")).noblank
          .each_with_index do |t, i|
          @anchors[t["id"]] = anchor_struct(
            (offset + i + 1).to_s, t, @labels["table"], "table",
            { unnumb: t["unnumbered"], container: false }
          )
          nested_notes(t)
        end
      end

      def cie_table_offset(clause)
        offset = 0
        clause.document.xpath(ns("//table[not(@unnumbered = 'true')]")).noblank
          .each do |t|
          return offset if t == clause || t.ancestors.any? { |a| a == clause }

          offset += 1
        end
        offset
      end
    end
  end
end
end
