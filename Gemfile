# frozen_string_literal: true

Encoding.default_external = Encoding::UTF_8
Encoding.default_internal = Encoding::UTF_8

source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}" }

gemspec

# mml 2.4.16 calls Lutaml::Model::GlobalContext.publish_snapshot!, which
# is not present in the released lutaml 0.12.x; stay on 2.4.15 until the
# mml/lutaml pair is fixed.
gem "mml", "< 2.4.16"

group :development, :test do
  gem "rake", "~> 13.0"
  gem "rspec", "~> 3.6"
  gem "rubocop", "~> 1"
end
