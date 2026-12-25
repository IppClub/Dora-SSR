# Update the tap only after both release archives have been produced.
require "digest"

tag = ENV.fetch("DORA_VERSION")
abort "Expected a release tag" unless tag.match?(/\Av\d+\.\d+\.\d+\z/)
directory = ARGV.fetch(0)
cask = ARGV.fetch(1)
arm, intel = %w[arm64 x86_64].map do |arch|
  file = File.join(directory, "dora-ssr-#{tag}-macos-#{arch}.zip")
  abort "Missing #{file}" unless File.size?(file)
  Digest::SHA256.file(file).hexdigest
end
abort "Identical architecture packages" if arm == intel

# Preserve the tap's description, install target, and other metadata.
text = File.read(cask)
header = <<~CASK
  arch arm: "arm64", intel: "x86_64"

  version "#{tag.delete_prefix("v")}"
  sha256 arm:   "#{arm}",
         intel: "#{intel}"

  url "https://github.com/IppClub/Dora-SSR/releases/download/v\#{version}/dora-ssr-v\#{version}-macos-\#{arch}.zip"
CASK
header = header.lines.map { |line| line.strip.empty? ? line : "  #{line}" }.join
pattern = /^  (?:arch .*\n\n  )?version "[^"]+"\n  sha256 [^\n]+\n(?: +intel: "[a-f0-9]+"\n)?\n  url "[^"]+-macos-[^"]+\.zip"\n/
abort "Unexpected Dora cask layout" unless text.sub!(pattern) { header }
text.sub!(/^  depends_on arch: :arm64\n/, "")
File.write(cask, text)
