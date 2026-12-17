module Metanorma
  module Cie
    class Cleanup < Iso::Cleanup
      # CIE documents go straight from the clause heading into the terms;
      # they do not carry the ISO "For the purposes of this document" or
      # terminology-database boilerplate.
      def term_defs_boilerplate(_div, _source, _term, _preface, _isodoc); end

      # CIE's notice is trilingual; use the same boilerplate for every
      # document language instead of the ISO per-language files. CIE
      # Technical Notes print no organisation boilerplate page.
      def boilerplate_file(xmldoc)
        doctype = xmldoc&.at("//bibdata/ext/doctype")&.text.to_s.strip
        return "" if doctype == "technical-note"

        File.join(@libdir, "boilerplate.adoc")
      end
    end
  end
end
