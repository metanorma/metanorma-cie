# frozen_string_literal: true

require "date"
require "relaton/cie"

module Metanorma
  module Cie
    module Document
      class Builder < ::Metanorma::Iso::Document::Builder
        # The CIE bibliographic record: the Relaton CIE item built from the
        # document attributes — the CIE identifier, the CIE publisher
        # organization (with the CIE logo), the CIE extension (doctype,
        # flavor, structured identifier and stagename), dates, status,
        # copyright and the DOI source.
        class Bibdata
          B = ::Relaton::Bib

          DATETYPES = %w[
            published adopted accessed created implemented obsoleted confirmed
            updated corrected issued circulated unchanged received vote-started
            vote-ended announced
          ].freeze

          ORG_NAME = "International Commission on Illumination"
          ORG_ABBR = "CIE"
          LOGO_PATH = File.expand_path(
            "../../themes/cie/assets/cie-logo.svg", __dir__
          )

          DOCTYPE_LABELS = {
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

          # The CIE structured identifier: the CIE document project number
          # (`CIE 001`) the semantic XML carries.
          class StructuredIdentifier < ::Relaton::Bib::StructuredIdentifier
            attribute :project_number, ::Relaton::Iso::ProjectNumber

            xml do
              map_element "project-number", to: :project_number
            end
          end

          # The CIE extension: the CIE extension plus the ISO elements the
          # CIE semantic XML carries (the stagename).
          class Ext < ::Relaton::Cie::Ext
            attribute :structuredidentifier, StructuredIdentifier,
                      collection: true, initialize_empty: true
            attribute :stagename, ::Relaton::Iso::Stagename

            def get_schema_version = nil

            xml do
              map_element "stagename", to: :stagename
            end
          end

          def self.build(node, converter: nil)
            new(node, converter).build
          end

          def initialize(node, converter = nil)
            @node = node
            @converter = converter
          end

          def build
            language = attr("language") || "en"
            item = ::Relaton::Cie::ItemData.new(
              type: "standard",
              title: titles,
              docidentifier: identifiers,
              docnumber: attr("docnumber"),
              date: dates,
              contributor: contributors,
              edition: edition,
              language: [language],
              script: [attr("script") ||
                       Metanorma::Utils.default_script(language)],
              status: status,
              copyright: copyright,
              source: sources,
            )
            item.ext = extension
            item.schema_version = nil
            item
          end

          private

          def attr(name)
            @node.attr(name)
          end

          def blank_to_nil(value)
            string = value.to_s.strip
            string.empty? ? nil : string
          end

          # ---- titles ----

          def titles
            list = []
            title_languages.each do |lang|
              text = blank_to_nil(attr("title-main-#{lang}"))
              next if text.nil?

              list.concat(titles_for(text, lang))
            end
            return list unless list.empty?

            text = blank_to_nil(attr("title"))
            return [] if text.nil?

            titles_for(text, attr("language") || "en")
          end

          def titles_for(text, lang)
            content = Metanorma::Utils.smartformat(text)
            [
              B::Title.new(type: "main", content: content, language: lang),
              B::Title.new(type: "title-main", content: content,
                           language: lang),
            ]
          end

          def title_languages
            @node.attributes.keys
                 .grep(/\Atitle-main-/)
                 .map { |name| name.sub(/\Atitle-main-/, "") }
                 .uniq
          end

          # ---- identifiers ----

          def identifiers
            identity = document_identity
            return [] if blank_to_nil(identity).nil?

            [B::Docidentifier.new(type: "CIE", content: identity,
                                  primary: true)]
          end

          # The CIE identifier (e.g. "CIE TN 001:2014") the flavor
          # converter derives for the document through Pubid::Cie.
          def document_identity
            value = converter_identity
            return value unless blank_to_nil(value).nil?

            fallback_identity
          end

          def converter_identity
            if defined?(::Metanorma::Cie::Converter) &&
                @converter.is_a?(::Metanorma::Cie::Converter)
              @converter.cie_identity(@node)
            end
          end

          def fallback_identity
            explicit = blank_to_nil(attr("docidentifier"))
            return explicit if explicit

            number = blank_to_nil(attr("docnumber"))
            return nil if number.nil?

            number = number.rjust(3, "0") if /\A\d{1,3}\z/.match?(number)
            prefix = doctype == "technical-note" ? "TN " : ""
            "CIE #{prefix}#{number}:#{id_year}"
          end

          def id_year
            (blank_to_nil(attr("copyright-year")) ||
              blank_to_nil(attr("updated-date")) ||
              blank_to_nil(attr("published-date")))&.sub(/-.*\z/, "") ||
              Date.today.year.to_s
          end

          # ---- dates ----

          def dates
            DATETYPES.filter_map do |type|
              value = attr("#{type}-date")
              B::Date.new(type: type, at: value) if value
            end
          end

          # ---- contributors ----

          def contributors
            [
              contributor("author"),
              contributor("authorizer", description: "Agency"),
              contributor("publisher", logo: true),
            ]
          end

          def contributor(role, description: nil, logo: false)
            B::Contributor.new(
              role: [B::Contributor::Role.new(
                type: role,
                description: description ? [B::LocalizedMarkedUpString.new(
                  content: description,
                )] : [],
              )],
              organization: organization(with_logo: logo),
            )
          end

          def organization(with_logo: false)
            attrs = {
              name: [B::TypedLocalizedString.new(
                content: organization_long,
              )],
              abbreviation: B::LocalizedString.new(
                content: organization_short,
              ),
            }
            attrs[:logo] = [logo_model] if with_logo
            B::Organization.new(**attrs)
          end

          def organization_long
            blank_to_nil(attr("publisher")) || ORG_NAME
          end

          def organization_short
            blank_to_nil(attr("publisher_abbr")) || ORG_ABBR
          end

          def logo_model
            path = logo_path
            image = ::Metanorma::Document::Relaton::LogoImage.new(
              src: path,
              mimetype: "image/svg+xml",
              inline_svg: ::Metanorma::Document::Builder::SvgImages
                .inline_content(path, attr("docdir") || Dir.pwd),
            )
            B::Logo.new(image: image)
          end

          def logo_path
            if defined?(::Metanorma::Cie::Converter) &&
                @converter.is_a?(::Metanorma::Cie::Converter)
              value = blank_to_nil(@converter.default_publisher_logo)
              return value if value
            end
            LOGO_PATH
          end

          # ---- edition, status, copyright, sources ----

          def edition
            value = blank_to_nil(attr("edition"))
            value ? B::Edition.new(content: value) : nil
          end

          def status
            stage = blank_to_nil(attr("docstage")) || blank_to_nil(attr("stage"))
            return nil if stage.nil?

            substage = blank_to_nil(attr("docsubstage")) ||
              blank_to_nil(attr("substage"))
            B::Status.new(
              stage: B::Status::Stage.new(content: stage),
              substage: substage ? B::Status::Stage.new(content: substage) : nil,
              iteration: blank_to_nil(attr("iteration")),
            )
          end

          def copyright
            from = blank_to_nil(attr("copyright-year")) || id_year
            [
              B::Copyright.new(
                from: from,
                owner: [B::ContributionInfo.new(
                  organization: organization(with_logo: true),
                )],
              ),
            ]
          end

          def sources
            doi = blank_to_nil(attr("doi"))
            return [] if doi.nil?

            doi = doi.sub(%r{\Ahttps?://(?:dx\.)?doi\.org/}i, "")
            [B::Uri.new(type: "doi", content: doi)]
          end

          # ---- extension ----

          def extension
            Ext.new(
              doctype: B::Doctype.new(content: doctype),
              flavor: "cie",
              structuredidentifier: [structured_identifier],
              stagename: stagename,
            )
          end

          def doctype
            value = blank_to_nil(
              attr("presentation-metadata-doctype-alias"),
            ) || blank_to_nil(attr("doctype")) || "technical-note"
            value.to_s.gsub(/\s+/, "-").downcase
          end

          def stagename
            base = DOCTYPE_LABELS[doctype] ||
              doctype.tr("-", " ").split.map(&:capitalize).join(" ")
            label = case blank_to_nil(attr("docstage")) ||
                       blank_to_nil(attr("stage"))
                    when "40" then "Draft #{base}"
                    when "50" then "Final Draft #{base}"
                    else base
                    end
            ::Relaton::Iso::Stagename.new(content: label)
          end

          def structured_identifier
            project = project_number
            StructuredIdentifier.new(
              project_number: project ? ::Relaton::Iso::ProjectNumber.new(
                content: project,
              ) : nil,
            )
          end

          def project_number
            number = blank_to_nil(attr("docnumber"))
            return nil if number.nil?

            digits = number.sub(/\ACIE\s+/i, "").sub(/\A(TN|PS|S)\s+/i, "")
            digits = digits.rjust(3, "0") if /\A\d{1,3}\z/.match?(digits)
            "CIE #{digits}"
          end
        end
      end
    end
  end
end
