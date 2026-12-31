require "metanorma/output"
require "metanorma/iso/pdf_convert"

module Metanorma
  module Cie
    class PdfConvert < ::Metanorma::Output::XslfoConvert
      def presentation_xml_converter
        Presentation::XMLConvert.new(language: @lang, script: @script)
      end

      def initialize(options)
        @libdir = File.expand_path("../../isodoc/cie", __dir__)
        super(options.merge(
          pdfstylesheet_override: File.expand_path("../../isodoc/cie/cie.xsl", __dir__)
        ))
      end

      def pdf_stylesheet(_docxml)
        File.join(iso_isodoc_dir, "iso.international-standard.xsl")
      end

      private

      def iso_isodoc_dir
        feature = $LOADED_FEATURES.find do |f|
          f.end_with?("/metanorma/iso/pdf_convert.rb")
        end
        return File.expand_path("../../isodoc/iso", File.dirname(feature)) if feature

        spec = Gem.loaded_specs["metanorma-iso"]
        spec ? File.join(spec.full_gem_path, "lib", "isodoc", "iso") : nil
      end
    end
  end
end
