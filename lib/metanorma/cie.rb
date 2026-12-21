module Metanorma
  module Cie
    autoload :VERSION, "metanorma/cie/version"
    autoload :Processor, "metanorma/cie/processor"
    autoload :Converter, "metanorma/cie/converter"
    autoload :Cleanup, "metanorma/cie/cleanup"
    autoload :Validate, "metanorma/cie/validate"
    autoload :Document, "metanorma/cie/document"
    autoload :Html, "metanorma/cie/html"
    autoload :TableCellImage, "metanorma/cie/table_cell_image"

    def self.i18nyaml_path(lang)
      lang = "en" unless %w(en fr de).include?(lang.to_s)
      File.expand_path("../isodoc/cie/i18n-#{lang}.yaml", __dir__)
    end
  end
end
