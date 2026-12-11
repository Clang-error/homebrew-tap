cask "clangnotch" do
  version "2.0.2"
  sha256 "466c759c50806d4be79db70effc9ca585f6e3c93ec93e1a0b77ee4bebf4a64ad"

  url "https://github.com/Clang-error/clangnotch/releases/download/v#{version}/ClangNotch.dmg"
  name "ClangNotch"
  desc "Monitor Claude Code, Codex, and Gemini from the notch"
  homepage "https://github.com/Clang-error/clangnotch"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: ">= :sonoma"

  app "ClangNotch.app"

  uninstall quit: "com.clangerror.ClangNotch"

  zap trash: [
    "~/Library/Application Support/ClangNotch",
    "~/Library/Caches/com.clangerror.ClangNotch",
    "~/Library/Preferences/com.clangerror.ClangNotch.plist",
  ]
end
