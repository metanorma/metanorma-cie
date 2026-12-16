# frozen_string_literal: true

require "metanorma/iso/html"

module Metanorma
  module Cie
    module Html
      autoload :Renderer, "metanorma/cie/html/renderer"

      THEMES_DIR = File.expand_path("themes", __dir__).freeze
      THEME_DIR = File.join(THEMES_DIR, "cie").freeze

      Metanorma::Html::Theme.register_themes_dir(THEMES_DIR)
    end
  end
end
