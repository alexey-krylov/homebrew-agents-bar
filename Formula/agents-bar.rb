class AgentsBar < Formula
  desc "Track Claude Code, Codex, Hooch Code and Kimi Code sessions in SwiftBar"
  homepage "https://github.com/alexey-krylov/AgentsBar"
  url "https://github.com/alexey-krylov/AgentsBar.git",
      tag:      "v1.1.1",
      revision: "d7245c521eaf2212859aea3457274656588b12e8"

  depends_on :macos

  def install
    # SwiftBar, Claude settings and the setup receipt must survive brew cleanup.
    inreplace "agentsbar/protocol.py", "ROOT = Path(__file__).resolve().parents[1]",
              "ROOT = Path(#{opt_libexec.to_s.dump})"
    inreplace "agentsbar/lifecycle.py" do |s|
      s.gsub! "link.resolve() == PLUGIN:", "link.resolve() == PLUGIN.resolve():"
      s.gsub! "(target.parent == ROOT or target.parent in ROOT.parents or ROOT in target.parent.parents)",
              "(target.parent == ROOT.resolve() or target.parent in ROOT.resolve().parents " \
              "or ROOT.resolve() in target.parent.parents)"
    end
    inreplace "providers/claude/setup_hook.py", 'Path(__file__).resolve().with_name("hook.py")',
              "Path(#{(opt_libexec/"providers/claude/hook.py").to_s.dump})"
    inreplace "providers/claude/compatibility.py", 'Path(__file__).with_name("notify.py")',
              "Path(#{(opt_libexec/"providers/claude/notify.py").to_s.dump})"

    libexec.install "agents-bar.5s.py", "agentsbar", "bin", "providers"
    bin.install_symlink libexec/"bin/agents-bar"
  end

  def caveats
    <<~EOS
      Install SwiftBar with brew install --cask swiftbar and select a plugins directory.
      Run agents-bar setup to link the plugin and register Claude hooks.
      Run agents-bar doctor to check your installation.
      Before uninstalling, run agents-bar teardown to remove these integrations.
    EOS
  end

  test do
    ENV["AGENTS_BAR_HOME"] = (testpath/"state").to_s
    ENV["CLAUDE_CONFIG_DIR"] = (testpath/"claude").to_s
    ENV["SWIFTBAR_PLUGINS_DIR"] = (testpath/"plugins").to_s

    assert_equal "agents-bar #{version}", shell_output("#{bin}/agents-bar version").strip
    system bin/"agents-bar", "setup", "--notifications", "--no-refresh"
    plugin = testpath/"plugins/agents-bar.5s.py"
    assert_equal opt_libexec/"agents-bar.5s.py", plugin.readlink
    settings = (testpath/"claude/settings.json").read
    assert_includes settings, "#{opt_libexec}/providers/claude/hook.py"
    assert_includes settings, "#{opt_libexec}/providers/claude/notify.py"
    assert_equal opt_libexec.to_s, JSON.parse((testpath/"state/installation.json").read)["checkout"]
    system bin/"agents-bar", "teardown", "--no-refresh"
    refute_path_exists plugin
    refute_includes (testpath/"claude/settings.json").read, opt_libexec.to_s
  end
end
