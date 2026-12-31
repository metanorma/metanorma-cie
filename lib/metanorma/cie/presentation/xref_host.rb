# frozen_string_literal: true

require "metanorma/presentation"
require "metanorma-iso"

module Metanorma
  module Cie
    module Presentation
    # The object handed to Xref.new for its ISO helpers. It renders no output.
    class XrefHost < Metanorma::Presentation::Convert
      include Metanorma::Iso::Presentation::BaseConvert
      include Metanorma::Iso::Presentation::Init
    end
  end
end
end
