cask "clangnotch" do
  version "2.1.0"
  sha256 "87bc2e8524894ef5cc79cb647729c95cf5d1ffa7cbeddb79bb8bc67307936937"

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
