# Parses the site's YAML files the way Jekyll does and reports every syntax
# error. In GitHub Actions each error becomes an annotation on the file and
# line, so a broken schedule shows up on the commit that broke it.
#
# Run locally with: ruby .github/scripts/check-yaml.rb

require "psych"

files = Dir.glob("_data/**/*.{yml,yaml}") + ["_config.yml", ".pages.yml"]
in_actions = ENV["GITHUB_ACTIONS"] == "true"
errors = 0

files.sort.each do |file|
  Psych.parse_file(file)
rescue Psych::SyntaxError => e
  errors += 1
  # libyaml reports where the enclosing block starts, so the actual mistake
  # (often a wrongly indented line) is at or a few lines after this line.
  message = "#{e.problem} #{e.context} starting here; check this entry and the lines after it".strip
  if in_actions
    puts "::error file=#{file},line=#{e.line},col=#{e.column}::YAML error: #{message}"
  else
    puts "#{file}:#{e.line}:#{e.column}: #{message}"
  end
end

if errors.zero?
  puts "#{files.size} YAML files OK"
else
  puts "#{errors} of #{files.size} YAML files have errors"
  exit 1
end
