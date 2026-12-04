cask "second-brain" do
  version "0.11.0"
  sha256 "7f541c36af2183e7ab9c7b0ad24e88d73c1dd5a16a34f6e5ba11ca10c9537fd5"

  url "https://github.com/heapworks-in/second-brain/releases/download/desktop-v#{version}/Second.Brain_#{version}_aarch64.dmg"
  name "Second Brain"
  desc "Local-first capture, search, planning and meeting recorder"
  homepage "https://heapworks-in.github.io/second-brain/"

  livecheck do
    url :url
    strategy :github_latest
    regex(/^desktop[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on arch: :arm64
  # The app ships the built server, not a Node runtime, and looks the other three up in
  # /opt/homebrew/bin at runtime -- each of them "off, not broken" when missing, which is how an
  # install without llama.cpp came to show "No summary yet" on every meeting. Declaring them is
  # what makes that impossible.
  depends_on formula: [
    "node",
    "llama.cpp",
    "whisper-cpp",
    "ffmpeg",
  ]
  depends_on macos: :monterey

  app "Second Brain.app"

  # The build is ad-hoc signed: clear the quarantine flag so Gatekeeper opens it.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Second Brain.app"]
  end

  # ~/Library/Application Support/second-brain is the database, the files and the models --
  # everything the app knows. com.second-brain.desktop is the extracted server build.
  zap trash: [
    "~/Library/Application Support/com.second-brain.desktop",
    "~/Library/Application Support/second-brain",
    "~/Library/Caches/com.second-brain.desktop",
    "~/Library/WebKit/com.second-brain.desktop",
  ]

  caveats <<~EOS
    First launch downloads about 6 GB of local models (transcription and summarising) and
    shows the progress. Everything stays on this Mac.

    Recording meetings needs Microphone and Screen Recording permission, and auto-record
    needs Calendar. macOS asks the first time each is used.

    Reading Slack and capturing window titles need Accessibility, which macOS cannot ask for
    on a helper's behalf. Add this file by hand in System Settings > Privacy & Security >
    Accessibility:

      ~/Library/Application Support/second-brain/bin/sb-activity

    ~/Library is hidden in Finder, so press Cmd-Shift-G in the file dialog and paste the path.
    You only have to do this once: the helper is signed by identity rather than by checksum, so
    the grant survives an update. Settings > Slack shows whether it is live.
  EOS
end
