cask "clangnotch" do
  version "2.2.0"
  sha256 "9cc31cf3a1389aea328ac6f164f7b3bcd11662fe14e65328695eda4d9a76e926"

  url "https://github.com/Clang-error/clangnotch/releases/download/v#{version}/ClangNotch.dmg"
  name "ClangNotch"
  desc "Monitor Claude Code, Codex, and Gemini from the notch"
  homepage "https://github.com/Clang-error/clangnotch"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :sonoma

  app "ClangNotch.app"

  uninstall quit: "com.clangerror.ClangNotch"

  zap trash: [
    "~/Library/Application Support/ClangNotch",
    "~/Library/Caches/com.clangerror.ClangNotch",
    "~/Library/Preferences/com.clangerror.ClangNotch.plist",
  ]
end
