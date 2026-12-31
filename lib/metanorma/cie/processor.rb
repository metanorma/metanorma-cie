require "metanorma/processor"

module Metanorma
  module Cie
    class Processor < Metanorma::Processor
      def initialize # rubocop:disable Lint/MissingSuper
        @short = :cie
        @input_format = :asciidoc
        @asciidoctor_backend = :cie
      end

      def output_formats
        super.merge(
          html: "html",
          pdf: "pdf",
        )
      end

      def fonts_manifest
        {
          "Carlito" => nil,
          "Calibri" => nil,
          "Arial" => nil,
          "Cambria" => nil,
          "Cambria Math" => nil,
          "Times New Roman" => nil,
          "Courier New" => nil,
          "Raleway" => nil,
          "Source Code Pro" => nil,
          "Source Han Sans" => nil,
          "Source Han Sans Normal" => nil,
          "STIX Two Math" => nil,
        }
      end

      def version
        "Metanorma::Cie #{Metanorma::Cie::VERSION}"
      end

      def output(xml, inname, outname, format, options = {})
        options_preprocess(options)
        case format
        when :html
          lang = options[:language] || "en"
          Metanorma::Core::Isodoc.create(
            :cie, presxml: false, html_engine: :document,
                  lang: lang,
                  script: options[:script] || "Latn",
                  i18nyaml: Metanorma::Cie.i18nyaml_path(lang)
          ).convert(inname, xml, nil, outname)
        when :pdf
          Metanorma::Cie::PdfConvert.new(options)
            .convert(inname, xml, nil, outname)
        when :presentation
          Metanorma::Cie::Presentation::XMLConvert.new(options)
            .convert(inname, xml, nil, outname)
        else
          super
        end
      end
    end
  end
end
