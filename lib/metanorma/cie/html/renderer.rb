# frozen_string_literal: true

require "metanorma/iso/html"

module Metanorma
  module Cie
    module Html
      class Renderer < Metanorma::Iso::Html::Renderer
        @theme_dir = THEME_DIR

        class << self
          attr_accessor :theme_dir
        end

        def resolve_theme
          return load_theme_override(@theme_override) if @theme_override

          if (dir = self.class.theme_dir)
            Metanorma::Html::Theme.from_theme_dir(dir)
          else
            Metanorma::Html::Theme.load(flavor_name)
          end
        end

        register_render "Metanorma::Cie::Document::Root", :render_document

        # ISO 3.5.50's render_document predates the front-matter slots; the
        # CIE theme's cover/intro templates need the newer assembly path.
        # This follows the ISO 3.5.63 implementation of the same method.
        def render_document(doc, **_opts)
          parts = []
          parts << render_front_matter(doc)
          parts << (render(doc.preface) || "") if doc.preface
          parts << (render_doc_title(doc) || "")

          collect_document_children(doc).each do |node|
            next if node.is_a?(String)
            next if is_title_element?(node, doc.sections)

            parts << (render(node) || "")
          end

          if doc.respond_to?(:indexsect) && doc.indexsect
            parts << (render(doc.indexsect) || "")
          end
          if doc.respond_to?(:colophon) && doc.colophon
            parts << (render(doc.colophon) || "")
          end
          parts << (render_footnotes_section || "")

          render_liquid("_main_content.html.liquid", {
                          "content" => parts.join,
                        })
        end

        # CIE prints an unnumbered author-date reference list: no ordinal
        # and no document identifier prefix.
        def render_bibitem(item, index, normative: false)
          return super if normative

          drop = Metanorma::Html::Drops::BiblioEntryDrop.new(
            id: safe_attr(item, :id),
            css_class: "biblio-entry",
            ordinal_html: nil,
            pubid_html: nil,
            url: nil,
            content_html: render_bibitem_content(item),
          )
          render_liquid("_biblio_entry.html.liquid", { "entry" => drop })
        end

        def render_boilerplate(boilerplate, **opts)
          if boilerplate.respond_to?(:boilerplate)
            return render_boilerplate_section(boilerplate)
          end

          super
        end

        # Collapse runs of whitespace in TOC entries: removing the ISO
        # obligation span from an annex label can leave adjacent spaces.
        def register_toc_entry(id:, level:, text:)
          super(id: id, level: level,
                text: text.to_s.gsub(/\s+/, " ").strip)
        end

        CIE_DOCTYPE_LABELS = {
          "technical-note" => "Technical Note",
          "technical-report" => "Technical Report",
          "international-standard" => "International Standard",
          "standard" => "International Standard",
          "position-statement" => "Position Statement",
          "proceedings" => "Proceedings",
          "conference-proceedings" => "Proceedings",
        }.freeze

        def front_matter_assigns(doc)
          super.merge(
            "publisher_logos" => publisher_logos_html(doc),
            "doctype_display" => cie_doctype_display(doc.bibdata),
            "isbn" => cie_isbn(doc.bibdata),
            "doi" => cie_doi(doc.bibdata),
          )
        end

        # The ISO renderer fixes the display title to English; CIE
        # documents may be French or German, so prefer the current
        # document language and fall back to English.
        def extract_display_title(bibdata)
          titles = safe_attr(bibdata, :titles)
          if titles.is_a?(Metanorma::Iso::Document::Metadata::TitleCollection)
            [language, "en"].each do |lang|
              title = bibdata.title_for(lang)
              text = title&.to_s
              return text unless text.nil? || text.empty?
            end
          end
          super
        end

        private

        def cie_doctype_display(bibdata)
          raw = cie_doctype_value(bibdata).to_s.strip
          return nil if raw.empty?

          CIE_DOCTYPE_LABELS.fetch(raw) do
            raw.split(/[-\s]+/).map(&:capitalize).join(" ")
          end
        end

        def cie_doctype_value(bibdata)
          elements = Array(safe_attr(safe_attr(bibdata, :ext),
                                     :doctype_element))
          chosen = elements.find do |d|
            safe_attr(d, :language).to_s == language.to_s
          end || elements.find do |d|
            safe_attr(d, :language).to_s.empty?
          end || elements.first
          safe_attr(chosen, :value)
        end

        def cie_isbn(bibdata)
          ids = Array(safe_attr(bibdata, :doc_identifier))
          id = ids.find { |i| safe_attr(i, :type).to_s.upcase == "ISBN" }
          safe_attr(id, :value)
        end

        def cie_doi(bibdata)
          uris = Array(safe_attr(bibdata, :uri))
          uri = uris.find do |u|
            safe_attr(u, :type).to_s.downcase == "doi"
          end
          return nil unless uri

          safe_attr(uri, :content) || safe_attr(uri, :value) || uri.to_s
        end
      end
    end
  end
end
