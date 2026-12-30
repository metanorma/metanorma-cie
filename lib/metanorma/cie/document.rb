# frozen_string_literal: true

require "metanorma/standoc"
require "metanorma/iso/document"

module Metanorma
  module Cie
    module Document
      autoload :Root, "metanorma/cie/document/root"
      autoload :Builder, "metanorma/cie/document/builder"
    end

    module Registers
      module_function

      def setup
        reg = Lutaml::Model::Register.new(:cie_document,
                                          fallback: [:iso_document])
        Lutaml::Model::GlobalRegister.register(reg)
      end
    end
  end
end

Metanorma::Cie::Registers.setup

require "metanorma-core"

if defined?(Metanorma::Core::Flavors)
  Metanorma::Core::Flavors.register(Metanorma::Core::Flavor.new(
    name: :cie,
    gem: "metanorma-cie",
    model_root: Metanorma::Cie::Document::Root,
    pubid_module: :"Pubid::Cie",
    renderers: { html: lambda do |_document, **_options|
      Metanorma::Cie::Html::Renderer
    end },
    html_engine: :document,
  ))
end
