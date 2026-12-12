# Prepended to a scratch copy's test helper by measure.rb for implementations
# that don't start SimpleCov themselves, so every arm is measured the same way.
require "simplecov"
SimpleCov.start do
  enable_coverage :branch
  add_filter "/test/"
  add_filter "Rakefile"
end
