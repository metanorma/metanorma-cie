# coding: utf-8

lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "metanorma/cie/version"

Gem::Specification.new do |spec|
  spec.name          = "metanorma-cie"
  spec.version       = Metanorma::Cie::VERSION
  spec.authors       = ["Ribose Inc."]
  spec.email         = ["open.source@ribose.com"]

  spec.summary       = "metanorma-cie lets you write CIE publications in AsciiDoc."
  spec.description   = <<~DESCRIPTION
    metanorma-cie lets you write publications of the International Commission
    on Illumination (CIE) in AsciiDoc syntax.
  DESCRIPTION

  spec.homepage      = "https://github.com/metanorma/metanorma-cie"
  spec.license       = "No-License"

  spec.metadata = {
    "rubygems_mfa_required" => "true",
  }

  spec.bindir        = "bin"
  spec.require_paths = ["lib"]
  spec.files         = `git ls-files -z`.split("\x0").reject do |f|
    f.match(%r{^(test|spec|features|bin|.github)/}) \
      || f.match(%r{Rakefile|bin/rspec})
  end
  spec.required_ruby_version = Gem::Requirement.new(">= 3.3.0")

  spec.add_dependency "metanorma", "~> 3.5.54"
  spec.add_dependency "metanorma-iso", ">= 3.4.2"
  spec.add_dependency "pubid", "~> 2.0.3"

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.6"
end
