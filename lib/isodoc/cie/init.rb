require "isodoc"
require "isodoc/iso/html_convert"
require "metanorma-iso"

module IsoDoc
  module Cie
    module Init
      def metadata_init(lang, script, locale, i18n)
        @meta = Metadata.new(lang, script, locale, i18n)
      end

      def xref_init(lang, script, _klass, i18n, options)
        html = IsoDoc::Iso::HtmlConvert.new(language: lang, script: script)
        @xrefs = Xref.new(lang, script, html, i18n, options)
      end

      def i18n_init(lang, script, locale, i18nyaml = nil)
        @i18n = I18n.new(lang, script, locale: locale,
                                       i18nyaml: cie_i18nyaml(i18nyaml || @i18nyaml))
      end

      # The metanorma-taste CIE taste supplies its own i18n.yaml; it
      # treats every technical-report as a Technical Note, which is the
      # old taste workaround for the missing CIE flavour. The CIE flavor
      # owns its own labels, so ignore the taste dictionary.
      def cie_i18nyaml(value)
        paths = Array(value).compact.reject do |p|
          p.is_a?(String) && p.include?("/metanorma-taste")
        end
        paths.empty? ? nil : paths
      end

      def clausedelim
        ""
      end

      def annotate_docid?(_id)
        false
      end
    end
  end
end
