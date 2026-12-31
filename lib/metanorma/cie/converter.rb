require "asciidoctor"
require "metanorma-iso"
require "pubid/cie"

module Metanorma
  module Cie
    class Converter < Iso::Converter
      register_for "cie"

      CIE_DOCTYPE_LABELS = {
        "technical-note" => "Technical Note",
        "technical-report" => "Technical Report",
        "international-standard" => "International Standard",
        "standard" => "International Standard",
        "position-statement" => "Position Statement",
        "proceedings" => "Proceedings",
        "conference-proceedings" => "Proceedings",
        "tutorial" => "Tutorial",
        "corrigendum" => "Corrigendum",
        "supplement" => "Supplement",
      }.freeze

      # These types print a type abbreviation between "CIE" and the number
      # (CIE TN 001:2014, CIE PS 001:2021). Pubid::Cie has no model for
      # them, so the flavour composes the printed form.
      CIE_PREFIX_DOCTYPES = {
        "technical-note" => "TN",
        "position-statement" => "PS",
      }.freeze

      CIE_DOCTYPE_DEFAULTS = {
        "technical-note" => "Technical Note",
        "technical-report" => "Technical Report",
        "international-standard" => "International Standard",
        "standard" => "International Standard",
        "position-statement" => "Position Statement",
        "proceedings" => "Proceedings",
        "conference-proceedings" => "Proceedings",
      }.freeze

      CIE_LANGUAGE_CODES = {
        "en" => "E",
        "fr" => "F",
        "de" => "G",
        "es" => "S",
      }.freeze

      # ── Flavor wiring (Iso::Converter hooks) ────────────────────────────

      # CIE reference lists are author-date lists in source order (the
      # order CIE publishes them in), not ISO's classes-then-number
      # ordering.
      def init_biblio(node)
        super
        @sort_biblio = node.attr("sort-biblio") == "true"
      end

      def toc_default
        { word_levels: 3, pdf_levels: 2, html_levels: 2 }
      end

      def boilerplate_file(_x_orig)
        File.join(@libdir, "boilerplate.adoc")
      end

      def html_converter(node)
        lang = node&.attr("language") || "en"
        Metanorma::Core::Isodoc.create(
          :cie, presxml: false, html_engine: :document,
                lang: lang,
                script: (node && html_extract_attributes(node)[:script]) ||
                  "Latn",
                i18nyaml: Metanorma::Cie.i18nyaml_path(lang)
        )
      end

      def pdf_converter(node)
        return if node.attr("no-pdf")

        if node.nil?
          Metanorma::Cie::PdfConvert.new({})
        else
          Metanorma::Cie::PdfConvert.new(pdf_extract_attributes(node))
        end
      end

      def presentation_xml_converter(node)
        if node.nil?
          Metanorma::Cie::Presentation::XMLConvert.new({})
        else
          Metanorma::Cie::Presentation::XMLConvert
            .new(doc_extract_attributes(node)
              .merge(output_formats: ::Metanorma::Cie::Processor.new.output_formats))
        end
      end

      # ── Publisher identity ──────────────────────────────────────────────

      def org_abbrev
        super.merge(
          "International Commission on Illumination" => "CIE",
          "International Commission on Illumination (CIE)" => "CIE",
          "Commission Internationale de l'Eclairage" => "CIE",
          "Commission Internationale de l'Éclairage" => "CIE",
          "Internationale Beleuchtungskommission" => "CIE",
        )
      end

      def default_publisher
        "International Commission on Illumination"
      end

      def default_publisher_logo
        File.join(__dir__, "themes", "cie", "assets", "cie-logo.svg")
      end

      def org_organization(node, xml, org)
        org = org.dup
        if org[:logo].to_s.empty? && org[:role] == "publisher" &&
            cie_publisher_name?(org[:name])
          org[:logo] = default_publisher_logo
        end
        super(node, xml, org)
      end

      def cie_publisher_name?(name)
        s = name.to_s
        s == default_publisher || s == "CIE" || org_abbrev.key?(s)
      end

      # ── Metadata ────────────────────────────────────────────────────────

      # The doctype the CIE flavor reasons about: the metanorma-taste CIE
      # taste rewrites technical-note to the ISO base type technical-report
      # and records the CIE type in presentation-metadata-doctype-alias.
      # The alias is the document's real CIE doctype.
      def cie_doctype(node)
        a = node.attr("presentation-metadata-doctype-alias")
        a.nil? || a.empty? ? doctype(node) : a
      end

      def metadata_doctype(node, xml)
        add_noko_elem(xml, "doctype", cie_doctype(node),
                      **attr_code(abbreviation: node.attr("doctype-abbrev")))
      end

      def metadata_source(node, xml)
        super
        doi = node.attr("doi")
        doi.nil? || doi.empty? and return
        doi = doi.strip.sub(%r{\Ahttps?://(?:dx\.)?doi\.org/}i, "")
        add_noko_elem(xml, "uri", doi, type: "doi")
      end

      def metadata_id(node, xml)
        if (node.attr("presentation-metadata-doctype-alias") ||
            cie_taste_docidentifier?(node)) && (id = cie_identity(node))
          add_noko_elem(xml, "docidentifier", id,
                        primary: "true", type: "CIE")
        else
          super
        end
      end

      # ISO emits English, French and Russian titles; CIE also carries
      # German titles.
      def title(node, xml)
        %w(en fr de ru).each do |lang|
          node.attr("title-main-#{lang}") or next
          title1(node, xml, lang)
        end
      end

      # The metanorma-taste CIE taste injects a :docidentifier: built from
      # its own generic template, which loses the CIE type markers (S / TN /
      # PS / language code). Recognize that generated value so the real
      # CIE identifier replaces it; an explicit user docidentifier still
      # wins.
      def cie_taste_docidentifier?(node)
        raw = node.attr("docidentifier").to_s.gsub(/\s+/, " ").strip
        raw.empty? and return false
        # The taste's Liquid template reaches the converter unrendered in
        # some compile paths.
        raw.include?("{{") && raw.include?("}}") and return true
        num = node.attr("docnumber").to_s
        num = num.rjust(3, "0")[-3, 3] if /\A\d+\z/.match?(num)
        generic = "CIE #{num}:#{cie_year(node)}"
        abbr = node.attr("doctype-abbrev").to_s.strip
        with_abbr = abbr.empty? ? generic : "CIE #{abbr} #{num}:#{cie_year(node)}"
        raw == generic || raw == with_abbr
      end

      def metadata_id_primary_type(_node)
        "CIE"
      end

      def metadata_id_primary(node, xml)
        id = cie_identity(node) or return
        add_noko_elem(xml, "docidentifier", id,
                      primary: "true", type: "CIE")
      end

      def metadata_id_nonprimary(node, xml); end

      def metadata_stage(node, xml)
        label = cie_stage_label(cie_doctype(node), get_stage(node))
        return unless label

        xml.stagename label,
                      **attr_code(abbreviation: node.attr("doctype-abbrev"))
      end

      def cie_stage_label(dt, stage)
        base = CIE_DOCTYPE_DEFAULTS[dt] ||
          dt.to_s.tr("-", " ").split.map(&:capitalize).join(" ")
        case stage.to_s
        when "40" then "Draft #{base}"
        when "50" then "Final Draft #{base}"
        else base
        end
      end

      def metadata_status(node, xml)
        stage = get_stage(node)
        substage = get_substage(node)
        xml.status do |s|
          add_noko_elem(s, "stage", stage,
                        **attr_code(abbreviation: node.attr("docstage-abbrev")))
          add_noko_elem(s, "substage", substage)
          add_noko_elem(s, "iteration", node.attr("iteration"))
        end
      end

      # ── Identifiers ─────────────────────────────────────────────────────

      def cie_identity(node)
        dt = cie_doctype(node)
        if (prefix = CIE_PREFIX_DOCTYPES[dt])
          return cie_prefixed_identifier(node, prefix)
        end

        cie_pubid_create(node, dt)&.to_s
      end

      def cie_prefixed_identifier(node, prefix)
        num = cie_number(node)
        num.empty? and return nil
        num = num.rjust(3, "0") if /\A\d{1,3}\z/.match?(num)
        "CIE #{prefix} #{num}:#{cie_year(node)}"
      end

      def cie_number(node)
        num = node.attr("docnumber").to_s.strip
        num = num.sub(/\ACIE\s+/i, "")
        num.sub(/\A(TN|PS|S)\s+/i, "")
      end

      def cie_year(node)
        iso_id_year(node)
      end

      def cie_language(node)
        lang = node.attr("language").to_s.strip
        lang.empty? and return nil
        code = CIE_LANGUAGE_CODES.fetch(lang.downcase, lang.upcase)
        Pubid::Cie::Components::Language.new(
          code: code, format: "slash_colon"
        )
      end

      def cie_stage_code(node)
        s = node.attr("cie-stage") || node.attr("docstage-abbrev")
        s = s.to_s.upcase
        %w(DIS DS).include?(s) ? s : nil
      end

      def cie_copublisher(node)
        v = node.attr("copublisher").to_s
        v.empty? and return nil
        v.split(/[;,]/).map(&:strip).reject(&:empty?).join("/")
      end

      def cie_pubid_create(node, dt)
        case dt
        when "international-standard", "standard"
          cie_standard_identifier(node, dt, s_prefix: true)
        when "technical-report"
          cie_standard_identifier(node, dt, s_prefix: false)
        when "proceedings", "conference-proceedings"
          num = cie_number(node).sub(/\Ax/i, "")
          Pubid::Cie::Identifiers::Conference.new(
            number: num, year: cie_year(node), style: "current"
          )
        end
      end

      def cie_standard_identifier(node, dt, s_prefix:)
        number = cie_number(node)
        number.empty? and return nil

        attrs = {
          number: number,
          part: blank_to_nil(node.attr("partnumber")),
          iteration: blank_to_nil(node.attr("iteration")),
          year: cie_year(node),
          style: "current",
        }
        attrs[:s_prefix] = true if s_prefix
        lang = s_prefix ? cie_language(node) : nil
        attrs[:language] = lang if lang
        stage = cie_stage_code(node)
        attrs[:stage] = stage if stage

        if (iso_ref = blank_to_nil(node.attr("iso-reference")))
          attrs[:iso_reference] = iso_ref.sub(/\AISO[\/\s]*/i, "").strip
          Pubid::Cie::Identifiers::Identical.new(**attrs.compact)
        elsif (iec = blank_to_nil(node.attr("iec-identifier")))
          attrs[:iec_identifier] = iec.sub(/\AIEC\s*/i, "").strip
          Pubid::Cie::Identifiers::DualPublished.new(**attrs.compact)
        elsif (cp = cie_copublisher(node))
          joint = attrs.slice(:number, :part, :iteration, :year, :style,
                              :stage).compact
          joint[:copublisher] = cp
          joint[:doc_type] = blank_to_nil(node.attr("doc-type")) ||
            (dt == "technical-report" ? "TR" : nil)
          Pubid::Cie::Identifiers::JointPublished.new(**joint.compact)
        else
          Pubid::Cie::Identifiers::Standard.new(**attrs.compact)
        end
      end

      def blank_to_nil(value)
        return nil if value.nil?

        s = value.to_s.strip
        s.empty? ? nil : s
      end
    end
  end
end
