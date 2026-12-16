require "isodoc"
require "isodoc/iso/pdf_convert"

module IsoDoc
  module Cie
    class PdfConvert < IsoDoc::XslfoPdfConvert
      def initialize(options)
        @libdir = File.dirname(__FILE__)
        super(options.merge(
          pdfstylesheet_override: File.expand_path("cie.xsl", __dir__)
        ))
      end

      def pdf_stylesheet(_docxml)
        File.join(iso_isodoc_dir, "iso.international-standard.xsl")
      end

      private

      def iso_isodoc_dir
        feature = $LOADED_FEATURES.find do |f|
          f.end_with?("/isodoc/iso/pdf_convert.rb")
        end
        return File.dirname(feature) if feature

        spec = Gem.loaded_specs["metanorma-iso"]
        spec ? File.join(spec.full_gem_path, "lib", "isodoc", "iso") : nil
      end
    end
  end
end
