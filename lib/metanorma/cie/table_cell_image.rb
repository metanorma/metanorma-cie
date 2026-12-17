# frozen_string_literal: true

# metanorma-document's TableCell XML mapping does not declare an `image`
# child, so inline images in table cells (CIE TN 010 polar-curve table)
# deserialise into empty cells in the document HTML engine. Add the
# mapping to the table-cell models before the presentation XML is parsed.
module Metanorma
  module Cie
    module TableCellImage
      module_function

      def apply!
        require "metanorma/document/components/tables/table_cell"
        require "metanorma/document/components/tables/text_table_cell"
        require "metanorma/document/components/tables/header_table_cell"
        require "metanorma/document/components/id_elements/image"

        image_class =
          Metanorma::Document::Components::IdElements::Image
        mapping =
          Metanorma::Document::Components::Tables::TableCellXmlMapping

        [Metanorma::Document::Components::Tables::TextTableCell,
         Metanorma::Document::Components::Tables::HeaderTableCell].each do |klass|
          next if klass.attributes.key?(:image) ||
            klass.attributes.key?("image")

          klass.attribute :image, image_class, collection: true
          element = klass.name.end_with?("TextTableCell") ? "td" : "th"
          klass.xml do
            element element
            mixed_content
            mapping.apply(self)
            map_element "image", to: :image
          end
        end
      end
    end
  end
end

Metanorma::Cie::TableCellImage.apply!
