# Formula for georgiosnikitas/homebrew-brain-break
class BrainBreak < Formula
  desc "An AI-powered terminal quiz app"
  homepage "https://www.npmjs.com/package/brain-break"
  url "https://registry.npmjs.org/brain-break/-/brain-break-1.18.5.tgz"
  sha256 "f0f1b8fe6a1b979d855dafce195b7a53c655b5d10dec59cb2feb504b48d4a671"
  license "MIT"

  depends_on "node"

  def install
    node_version = Utils.safe_popen_read(Formula["node"].opt_bin/"node", "--version").strip
    odie "brain-break requires Node.js >= 22.0.0 (found #{node_version})" if Version.new(node_version.delete_prefix("v")) < Version.new("22.0.0")

    # The npm tarball already contains dist/, but not the TypeScript sources.
    system "npm", "install", "--omit=dev", "--ignore-scripts", "--no-audit", "--no-fund"
    system "node_modules/.bin/patch-package", "--error-on-fail"

    chmod 0755, "dist/index.js"

    libexec.install "dist", "node_modules", "package.json"

    (bin/"brain-break").write_env_script "#{libexec}/dist/index.js",
      PATH: "#{Formula["node"].opt_bin}:$PATH"
  end

  test do
    assert_match "brain-break", shell_output("#{bin}/brain-break 2>&1", 1)
  end
end
