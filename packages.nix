pkgs:
let
  inherit (pkgs) lib;
  release = pkgs.callPackage ./release-package.nix;
  npm = pkgs.callPackage ./npm-package.nix;
  okf = lib.importJSON ./sources/okf-validate.json;
  okfPython = pkgs.python3.withPackages (ps: [ ps.pyyaml ]);
in
{
  okf-validate = pkgs.stdenvNoCC.mkDerivation {
    pname = "okf-validate";
    inherit (okf) version;
    src = pkgs.fetchFromGitHub {
      owner = "open-knowledge-format";
      repo = "open-knowledge-format";
      inherit (okf) rev hash;
    };

    nativeBuildInputs = [ pkgs.makeWrapper ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -Dm644 skills/okf-generate/scripts/validate.py "$out/libexec/okf-validate/validate.py"
      install -Dm644 LICENSE.md "$out/share/licenses/okf-validate/LICENSE.md"
      makeWrapper "${okfPython}/bin/python3" "$out/bin/okf-validate" \
        --add-flags "$out/libexec/okf-validate/validate.py"
      runHook postInstall
    '';

    meta = {
      description = "Official Open Knowledge Format bundle validator";
      homepage = "https://github.com/open-knowledge-format/open-knowledge-format";
      license = lib.licenses.asl20;
      mainProgram = "okf-validate";
      platforms = lib.platforms.unix;
    };
  };

  panepals = release {
    pname = "panepals";
    mainProgram = "panepals";
    description = "PanePals messaging for AI agents in tmux";
    homepage = "https://github.com/i9wa4/tmux-panepals";
    license = lib.licenses.mit;
    releaseUrl = version: "https://github.com/i9wa4/tmux-panepals/releases/download/v${version}";
  };
  markdown-formatter = release {
    pname = "markdown-formatter";
    mainProgram = "markdown-formatter";
    description = "Format Markdown headings and tables";
    homepage = "https://github.com/i9wa4/markdown-formatter";
    license = lib.licenses.mit;
    releaseUrl = version: "https://github.com/i9wa4/markdown-formatter/releases/download/v${version}";
    postInstall = ''
      ln -s markdown-formatter "$out/bin/mdfmt"
    '';
  };
  backlog-md = release {
    pname = "backlog-md";
    mainProgram = "backlog";
    description = "Markdown-based task management for Git repositories";
    homepage = "https://github.com/MrLesk/Backlog.md";
    license = lib.licenses.mit;
    releaseUrl = version: "https://github.com/MrLesk/Backlog.md/releases/download/v${version}";
    preserveBinary = true;
  };
  waza = release {
    pname = "waza";
    mainProgram = "waza";
    description = "CLI / Framework for Agent Skills";
    homepage = "https://github.com/microsoft/waza";
    license = lib.licenses.mit;
    releaseUrl = version: "https://github.com/microsoft/waza/releases/download/v${version}";
  };
  databricks-cli = release {
    pname = "databricks-cli";
    mainProgram = "databricks";
    description = "Databricks CLI";
    homepage = "https://github.com/databricks/cli";
    license = lib.licenses.databricks; # Databricks License
    releaseUrl = version: "https://github.com/databricks/cli/releases/download/v${version}";
  };
  reco = release {
    pname = "reco";
    mainProgram = "reco";
    description = "Repository Configurator CLI";
    homepage = "https://github.com/tmknom/reco";
    license = lib.licenses.asl20;
    releaseUrl = version: "https://github.com/tmknom/reco/releases/download/v${version}";
  };
  terraform = release {
    pname = "terraform";
    mainProgram = "terraform";
    description = "Infrastructure as code";
    homepage = "https://developer.hashicorp.com/terraform";
    license = lib.licenses.unfree; # Business Source License 1.1
    releaseUrl = version: "https://releases.hashicorp.com/terraform/${version}";
  };
  safe-chain = release {
    pname = "safe-chain";
    # A binary under bin/ writes certificates beside it in the read-only store.
    installInLibexec = true;
    mainProgram = "safe-chain";
    description = "Check package installs for known malware";
    homepage = "https://github.com/AikidoSec/safe-chain";
    license = lib.licenses.agpl3Only;
    releaseUrl = version: "https://github.com/AikidoSec/safe-chain/releases/download/${version}";
  };
  cf = npm {
    pname = "cf";
    description = "Cloudflare CLI";
    homepage = "https://github.com/cloudflare/cf";
    license = [
      lib.licenses.mit
      lib.licenses.asl20
    ];
  };
  vde-layout = npm {
    pname = "vde-layout";
    description = "Manage tmux layouts";
    homepage = "https://github.com/yuki-yano/vde-layout";
    license = lib.licenses.mit;
  };
  vde-monitor = npm {
    pname = "vde-monitor";
    description = "Monitor development environments";
    homepage = "https://github.com/yuki-yano/vde-monitor";
    license = lib.licenses.mit;
  };
}
