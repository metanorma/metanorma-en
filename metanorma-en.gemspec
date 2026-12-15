# frozen_string_literal: true

lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "metanorma/en/version"

Gem::Specification.new do |spec|
  spec.name          = "metanorma-en"
  spec.version       = Metanorma::En::VERSION
  spec.authors       = ["Ribose Inc."]
  spec.email         = ["open.source@ribose.com"]

  spec.summary       = "metanorma-en lets you write CEN and CENELEC " \
                       "European Standards (EN) in AsciiDoc."
  spec.description   = <<~DESCRIPTION
    metanorma-en lets you write CEN and CENELEC European Standards (EN)
    in AsciiDoc. It is the middle layer of the European adoption chains:
    an EN document carries its European foreword before, and its
    European annexes after, the ISO/IEC text it adopts.
  DESCRIPTION
  spec.homepage      = "https://github.com/metanorma/metanorma-en"
  spec.license       = "BSD-2-Clause"

  spec.metadata = {
    "rubygems_mfa_required" => "true",
  }

  spec.require_paths = ["lib"]
  spec.files         = `git ls-files -z`.split("\x0").reject do |f|
    f.match(%r{^(test|spec|features|bin|.github)/}) ||
      f.match(%r{Rakefile|bin/rspec})
  end
  spec.required_ruby_version = Gem::Requirement.new(">= 3.3.0")

  spec.add_dependency "metanorma-iso", "~> 3.5"
end
