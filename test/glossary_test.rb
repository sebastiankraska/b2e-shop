require "test_helper"

# German text uses the technical terms of docs/GLOSSAR.md, never the made-up
# translations in its "Nicht so" column.
class GlossaryTest < ActiveSupport::TestCase
  GLOSSARY = Rails.root.join("docs/GLOSSAR.md").read
  SOURCES = %w[README.md docs/**/*.md config/**/*.yml app/**/*.{rb,erb,js}]

  BANNED = GLOSSARY[/^## 📋 Begriffe\n(.*?)^## /m, 1].lines.grep(/\A\|/).drop(2)
    .flat_map { _1.split("|")[3].split(",").map(&:strip) }
    .grep(/\A[[:alpha:]-]+\z/)

  # A banned word with any German ending, but not as part of a longer word.
  CALQUE = /(?<![[:alnum:]])(?:#{BANNED.map { "(?i:#{_1[0]})#{_1[1..]}" }.join("|")})(?:e|em|en|er|es|n|s)?(?![[:alnum:]])/

  test "German text keeps the technical terms" do
    hits = Dir.glob(SOURCES, base: Rails.root).excluding("docs/GLOSSAR.md").flat_map do |path|
      Rails.root.join(path).readlines.each_with_index.filter_map do |line, index|
        "#{path}:#{index + 1}: #{line[CALQUE]}" if line.match?(CALQUE)
      end
    end

    assert_empty hits, "Nimm den Begriff aus docs/GLOSSAR.md:\n#{hits.join("\n")}"
  end

  test "the check finds a calque in any form, and nothing else" do
    assert_match CALQUE, "Die Werkzeuge des Agenten"
    assert_match CALQUE, "ein Knopf"
    assert_no_match CALQUE, "Werkzeugkasten, Karte, Tool, Button"
  end
end
