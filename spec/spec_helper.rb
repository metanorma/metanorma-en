# frozen_string_literal: true

require "metanorma/en"

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
end
