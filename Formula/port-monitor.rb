class PortMonitor < Formula
  desc "Menu bar app that shows which dev servers are listening on your ports"
  homepage "https://github.com/AriaLian/port-monitor"
  url "https://github.com/AriaLian/port-monitor/archive/refs/tags/v0.1.2.tar.gz"
  sha256 "31f02bf6b7961a2b76d37c8f50828a77732b1ba623edeb55708a1627682a42b8"
  license "MIT"

  depends_on macos: :sonoma

  def install
    # SwiftPM's own sandbox cannot nest inside Homebrew's build sandbox.
    args = ["--disable-sandbox", "-c", "release"]
    system "swift", "build", *args
    # The output folder differs between SwiftPM versions.
    bin = Utils.safe_popen_read("swift", "build", *args, "--show-bin-path").chomp

    contents = prefix/"PortMonitor.app/Contents"
    (contents/"MacOS").install "#{bin}/PortMonitor"
    contents.install "Resources/Info.plist"
    (contents/"Resources/Icons").install Dir["Resources/Icons/*.svg"]
    (contents/"Resources").install "Resources/AppIcon.icns"
    system "codesign", "--force", "--sign", "-", prefix/"PortMonitor.app"
  end

  def caveats
    <<~EOS
      Port Monitor is a menu bar app. To find it in Launchpad and Spotlight, link it into ~/Applications
      (if you installed it from a download before, quit it and delete that copy first):
        mkdir -p ~/Applications && ln -sfn #{opt_prefix}/PortMonitor.app ~/Applications/PortMonitor.app

      Then open it once; it starts at login from then on:
        open ~/Applications/PortMonitor.app
    EOS
  end

  test do
    assert_path_exists prefix/"PortMonitor.app/Contents/MacOS/PortMonitor"
    assert_match "login item", shell_output("#{prefix}/PortMonitor.app/Contents/MacOS/PortMonitor --dump")
  end
end
