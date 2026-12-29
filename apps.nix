{ pkgs, packages }:
let
  app =
    name: runtimeInputs: text:
    pkgs.writeShellApplication {
      inherit name runtimeInputs text;
      meta = {
        mainProgram = name;
        description = "Run the overlay ${name} task";
      };
    };
in
{
  update =
    app "update"
      (with pkgs; [
        coreutils
        curl
        gawk
        gh
        gnupg
        jq
        nix
      ])
      ''
        exec ${pkgs.bash}/bin/bash ${./scripts/update-release.sh} "$@"
      '';

  scan =
    app "scan"
      [
        packages.safe-chain
        pkgs.nodejs_24
        pkgs.coreutils
      ]
      ''
        work="$(mktemp -d)"
        trap 'rm -rf "$work"' EXIT
        for dir in npm/*/; do
          cp "$dir/package.json" "$dir/package-lock.json" "$work/"
          for target in linux-x64 linux-arm64 darwin-arm64; do
            echo "$dir $target"
            (cd "$work" && safe-chain npm ci --ignore-scripts --no-audit --no-fund \
              --os="''${target%-*}" --cpu="''${target#*-}" --include=optional \
              --cache="$(mktemp -d "$work/cache.XXXXXX")")
          done
        done
      '';

  smoke = app "smoke" [ pkgs.jq ] ''
    for source in sources/*.json; do
      name="''${source#sources/}"
      flag=--version
      case "$name" in
        panepals.json|markdown-formatter.json) flag=version ;;
        backlog-md.json|okf-validate.json) continue ;;
      esac
      output="$(nix run ".#''${name%.json}" -- "$flag")"
      echo "$output"
      [[ $output == *"$(jq -r .version "$source")"* ]]
    done
    work="$(mktemp -d)"
    trap 'rm -rf "$work"' EXIT
    backlog="${packages.backlog-md}/bin/backlog"
    cmp "${packages.backlog-md.src}" "$backlog"
    mkdir -p "$work/home" "$work/repo"
    (
      cd "$work/repo"
      fixture=(env -i "HOME=$work/home" "PATH=${pkgs.gitMinimal}/bin:/usr/bin:/bin" "BACKLOG_CWD=$work/repo" "$backlog")
      version="$("''${fixture[@]}" --version)"
      echo "$version"
      [[ $version == "${packages.backlog-md.version}" ]]
      "''${fixture[@]}" init "Overlay smoke" --defaults --no-git --no-agent-instructions --check-branches false --include-remote false
      "''${fixture[@]}" task create "Overlay synthetic task"
      "''${fixture[@]}" task list --plain | grep -F 'Overlay synthetic task'
    )
    ${packages.okf-validate}/bin/okf-validate --help
    ${packages.cf}/bin/cf --version
    ${packages.vde-layout}/bin/vde-layout --help
    ${packages.vde-monitor}/bin/vde-monitor claude hooks print | jq -e '.hooks | has("PreToolUse")'
    test -x ${packages.markdown-formatter}/bin/mdfmt
    test -x ${packages.cf}/bin/cloudflare
    test -x ${packages.vde-monitor}/bin/vde-monitor-hook
  '';
}
