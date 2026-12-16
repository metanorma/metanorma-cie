module Metanorma
  module Cie
    class Validate < Iso::Validate
      def validation_flavor
        "cie"
      end

      # CIE uses its own document-type repertoire; ISO_5 would flag the
      # CIE doctypes (technical-note, position-statement, proceedings) as
      # unrecognised ISO document types.
      def validation_profile
        Metanorma::Iso::Validation::Profile.new(
          name: "cie", except_codes: ["ISO_5"]
        )
      end
    end
  end
end
