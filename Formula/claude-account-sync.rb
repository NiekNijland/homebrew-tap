class ClaudeAccountSync < Formula
  include Language::Python::Shebang

  desc "Sync Claude desktop Code sessions, scheduled tasks and browser logins"
  homepage "https://github.com/NiekNijland/claude-desktop-account-sync"
  url "https://github.com/NiekNijland/claude-desktop-account-sync/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "209ee25f103289f92214b8ee5e47c93351f3d9f5d7a51bd70c96e96f2e3cd495"
  license "MIT"

  depends_on :macos
  depends_on "python@3.13"

  def install
    rewrite_shebang python_shebang_rewrite_info(formula_opt_bin("python@3.13")/"python3.13"), "claude-account-sync"
    bin.install "claude-account-sync"
  end

  service do
    run [opt_bin/"claude-account-sync", "--agent", "--schedules"]
    run_type :interval
    interval 60
    process_type :background
    log_path "#{Dir.home}/Library/Logs/claude-account-sync.log"
    error_log_path "#{Dir.home}/Library/Logs/claude-account-sync.log"
  end

  def caveats
    <<~EOS
      Sign in with both accounts in the Claude desktop app first, then see what
      would change:
        claude-account-sync check
      If it says the scheduled tasks differ, merge them once (otherwise the
      newest list replaces the others):
        claude-account-sync --union
      Start the sync (every minute, sessions and scheduled tasks):
        brew services start claude-account-sync
      To also bring back the built-in browser's logins after an account switch:
        claude-account-sync browser-on
      Before uninstalling, delete its cookie snapshots with:
        claude-account-sync browser-off
      After upgrading from 0.3.x, restart the service once so it gets --agent:
        brew services restart claude-account-sync
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claude-account-sync --version")
  end
end
