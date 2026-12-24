# frozen_string_literal: true

require "isodoc"
require "metanorma-iso"

module IsoDoc
  module Cie
    # The object handed to Xref.new for its ISO helpers. It renders no output.
    class XrefHost < IsoDoc::Convert
      include IsoDoc::Iso::BaseConvert
      include IsoDoc::Iso::Init
    end
  end
end
