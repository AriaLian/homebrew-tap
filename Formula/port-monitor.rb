class PortMonitor < Formula
  desc "Menu bar app that shows which dev servers are listening on your ports"
  homepage "https://github.com/AriaLian/port-monitor"
  url "https://github.com/AriaLian/port-monitor/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "90b86c81784b530d3aa073846509cdf9807c9f1838cd5a159350397eee3f8956"
  license "MIT"

  depends_on macos: :sonoma

  def install
    # SwiftPM's own sandbox cannot nest inside Homebrew's build sandbox.
    system "swift", "build", "--disable-sandbox", "-c", "release"

    contents = prefix/"PortMonitor.app/Contents"
    (contents/"MacOS").install ".build/release/PortMonitor"
    contents.install "Resources/Info.plist"
    (contents/"Resources/Icons").install Dir["Resources/Icons/*.svg"]
    (contents/"Resources").install "Resources/AppIcon.icns"
    system "codesign", "--force", "--sign", "-", prefix/"PortMonitor.app"
  end

  def caveats
    <<~EOS
      Port Monitor is a menu bar app. To find it in Launchpad and Spotlight, link it into ~/Applications:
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
