# frozen_string_literal: true

require "liquid"
require "metanorma/iso/document"

module Metanorma
  module Cie
    module Document
      # The CIE document builder over the ISO document vocabulary: the CIE
      # bibliographic record (Relaton CIE), the preamble as the foreword, and
      # the CIE boilerplate (technical notes carry none).
      class Builder < ::Metanorma::Iso::Document::Builder
        autoload :Bibdata, "#{__dir__}/builder/bibdata"

        def build_body(root, body)
          root.preface ||= ISO::Sections::IsoPreface.new
          root.preface.foreword ||= []
          root.sections.clause ||= []
          root.annex ||= []
          root.bibliography ||=
            ::Metanorma::Standoc::Document::Sections::BibliographySection.new
          root.bibliography.references ||= []

          # Resolve the bibliography entries before the body is built, so a
          # term source can read the cited item's identifier, and number the
          # bibliography in its sorted order before citations render their
          # citeas identifiers.
          @eref_status_noted = {}
          @bibliography_orders = {}.compare_by_identity
          prefetch_bibliography(body)
          presort_bibliography(body)

          blocks = Array(body).reject do |node|
            comment?(node) || document_title?(node)
          end.flat_map do |node|
            node.is_a?(CORE::PreambleElement) ? Array(node.children) : [node]
          end
          # The bibliography is hoisted ahead of the document header by the
          # source adapter; the preamble still ends at the first section.
          bibliographies, flow = blocks.partition do |node|
            node.is_a?(CORE::Bibliography)
          end
          leading, rest = split_leading(flow)
          add_foreword(root, leading) unless leading.empty?

          rest.each do |node|
            add_iso_section(root, node) if node.is_a?(CORE::SectionElement)
          end
          bibliographies.each do |node|
            add_references(root, node,
                           normative: normative_references?(node))
          end
          add_boilerplate(root)
          root
        end

        private

        # The document's bibliographic record: the Relaton CIE item built
        # from the document attributes.
        def bibliography_data(_document)
          raise ArgumentError,
                "The CIE document model needs the flavor converter" unless @converter

          Bibdata.build(@node, converter: @converter)
        end

        # The preamble (the blocks before the first section) is the foreword;
        # a header or a bibliography ends it.
        def split_leading(blocks)
          index = blocks.index do |node|
            node.is_a?(CORE::SectionElement) ||
              node.is_a?(CORE::HeaderElement) ||
              node.is_a?(CORE::Bibliography)
          end
          return [blocks, []] if index.nil?
          return [[], blocks] if index.zero?

          [blocks[0...index], blocks[index..]]
        end

        def document_title?(node)
          node.is_a?(CORE::HeaderElement) && node.document_title?
        end

        # A `[heading=...]` block attribute names the section kind the
        # source declares (e.g. `[heading=clause]` on a CIE Introduction
        # keeps it a clause rather than a preface Introduction, and
        # `[heading=Terms and definitions]` forces the terms section).
        def clause_type(node)
          heading = attribute_value(node, "heading")
          return super if heading.nil? || heading.strip.empty?

          types = ::Metanorma::Document::ClauseTypes.default
          declared = types.entry_for_type(heading)
          return declared if declared

          types.type_for(heading, language: document_language)
        end

        # CIE Technical Notes print no organization boilerplate page; other
        # CIE document types use the flavor's single boilerplate template.
        def boilerplate_template_path
          return nil if boilerplate_doctype == "technical-note"

          path = File.expand_path("../boilerplate.adoc", __dir__)
          File.file?(path) ? path : nil
        end

        def boilerplate_doctype
          value = @node&.attr("presentation-metadata-doctype-alias").to_s.strip
          value = @node&.attr("doctype").to_s.strip if value.empty?
          value.gsub(/\s+/, "-").downcase
        end

        def boilerplate_template_vars(root)
          super.merge("docyear" => boilerplate_docyear(root))
        end

        def boilerplate_docyear(root)
          Array(root.bibdata&.copyright).first&.from.to_s
        end

        def boilerplate_paragraph(node, path)
          paragraph = super
          role = node.attr("role")
          paragraph.class_attr = role unless role.to_s.empty?
          paragraph
        end

        # The CIE boilerplate template's `pass:[...]` list markers parse as
        # raw inline elements; their content is the literal text.
        def boilerplate_inline(paragraph, node, path)
          Array(node.children).each_with_index do |child, index|
            if child.is_a?(CORE::RawInlineElement)
              boilerplate_text(paragraph, child.content.to_s)
            elsif child.is_a?(CORE::TextContent)
              boilerplate_text(paragraph, child.text.to_s)
            else
              inline(paragraph, child, "#{path}/#{index}")
              append(paragraph, "#text", " ") if
                child.is_a?(CORE::HardLineBreakElement)
            end
          end
        end
      end
    end
  end
end
