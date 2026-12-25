{
  den.aspects.llm.claude = {
    homeManager = {
      pkgs,
      lib,
      config,
      ...
    }: let
      # Cloudflare Access credentials shared by every mcp.azizovich.uz server.
      cfAccessEnv = {
        CF_ID.file = config.sops.secrets.cfAccessClientId.path;
        CF_SECRET.file = config.sops.secrets.cfAccessClientSecret.path;
      };

      # mcp-remote expands ${CF_ID} / ${CF_SECRET} from the environment, so the
      # header arguments stay free of credentials in the nix store.
      behindCfAccess = path: {
        command = "npx";
        args = [
          "-y"
          "mcp-remote"
          "https://mcp.azizovich.uz/${path}/mcp"
          "--header"
          "CF-Access-Client-Id:\${CF_ID}"
          "--header"
          "CF-Access-Client-Secret:\${CF_SECRET}"
        ];
        env = cfAccessEnv;
      };

      version = "2.1.326";

      claude-code = pkgs.claude-code.override {
        manifest = pkgs.lib.importJSON (builtins.fetchurl {
          url = "https://downloads.claude.ai/claude-code-releases/${version}/manifest.zst.json";
          sha256 = "1pf1m6nmfd3v0m2sk7y356n42jx6g2h9b0abximkc4fsx9pxsn58";
        });
      };

      pretooluseGuard = pkgs.writeShellApplication {
        name = "claude-pretooluse-guard";
        runtimeInputs = with pkgs; [jq gnugrep git];
        text = builtins.readFile ./hooks/pretooluse-guard.sh;
      };
    in {
      sops.secrets = {
        cfAccessClientId = {};
        cfAccessClientSecret = {};
        sentryAccessToken = {};
        githubToken = {};
      };

      home.packages = with pkgs; [
        nodejs
        github-mcp-server
        # Structural code search for Claude (see "Finding code" in CLAUDE.md).
        ast-grep
      ];

      # The pinned nixpkgs claude-code wrapper only sets CLAUDE_CODE_CERT_STORE=system,
      # which fails TLS verification on darwin; point it at the system CA bundle.
      home.sessionVariables.NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";

      programs.claude-code = {
        enable = true;
        package = claude-code;
        enableMcpIntegration = true;

        # Bundled into the generated HM plugin as .lsp.json and loaded via
        # --plugin-dir, giving Claude diagnostics and go-to-definition.
        # Absolute store paths so it does not depend on PATH.
        lspServers = let
          hpkgs = pkgs.haskell.packages."ghc912";
        in {
          go = {
            command = lib.getExe pkgs.gopls;
            args = ["serve"];
            extensionToLanguage.".go" = "go";
          };
          nix = {
            command = lib.getExe pkgs.nil;
            extensionToLanguage.".nix" = "nix";
          };
          haskell = {
            command = "${hpkgs.haskell-language-server}/bin/haskell-language-server";
            args = ["--lsp"];
            extensionToLanguage = {
              ".hs" = "haskell";
              ".lhs" = "haskell";
            };
          };
          rust = {
            command = lib.getExe pkgs.rust-analyzer;
            extensionToLanguage.".rs" = "rust";
          };
          # Falls back to its bundled tsserver when the project has none.
          typescript = {
            command = lib.getExe pkgs.typescript-language-server;
            args = ["--stdio"];
            extensionToLanguage = {
              ".ts" = "typescript";
              ".tsx" = "typescriptreact";
              ".mts" = "typescript";
              ".cts" = "typescript";
              ".js" = "javascript";
              ".jsx" = "javascriptreact";
              ".mjs" = "javascript";
              ".cjs" = "javascript";
            };
          };
          python = {
            command = "${pkgs.pyright}/bin/pyright-langserver";
            args = ["--stdio"];
            extensionToLanguage.".py" = "python";
          };
          # phpactor rather than intelephense, which is unfree.
          php = {
            command = lib.getExe pkgs.phpactor;
            args = ["language-server"];
            extensionToLanguage.".php" = "php";
          };
        };

        # ~/.claude/CLAUDE.md -- loaded into every session.
        context = ./CLAUDE.md;

        agentsDir = ./agents;

        # Output styles replace part of the built-in system prompt.
        # Switch at runtime with /output-style.
        outputStyles.grounded = ./output-styles/grounded.md;

        settings = {
          outputStyle = "grounded";
          agent = "manager";
          attribution = {
            commit = "";
            pr = "";
          };

          permissions = {
            ask = [
              "Bash(git commit)"
              "Bash(git commit *)"
              "Bash(git -C * commit *)"
              "Bash(git -c * commit *)"
              "Bash(git push)"
              "Bash(git push *)"
              "Bash(git -C * push *)"
              "Bash(git -c * push *)"
            ];
            deny = [
              "Read(~/.config/sops-nix/**)"
              "Read(//private/var/folders/**/secrets.d/**)"
              "Read(//var/folders/**/secrets.d/**)"
              "Agent(Explore)"
              "Agent(Plan)"
              "Agent(general-purpose)"
            ];
          };

          hooks.PreToolUse = [
            {
              matcher = "Bash|Write|Edit";
              hooks = [
                {
                  type = "command";
                  command = lib.getExe pretooluseGuard;
                  onFailure = "block";
                }
              ];
            }
          ];

          # Applied to every session.
          env = {
            DISABLE_TELEMETRY = "1";
            DISABLE_ERROR_REPORTING = "1";
            CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
            CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
          };
        };
      };

      programs.mcp = {
        enable = true;

        servers = {
          voicelab = behindCfAccess "voicelab";
          Anima2d-mcp = behindCfAccess "anima2d";
          code-graph-mcp = behindCfAccess "code-graph";
          forgejo = behindCfAccess "forgejo";
          knowledge = behindCfAccess "knowledge";
          dev-docs = behindCfAccess "docs";
          k8s = behindCfAccess "k8s";
          logs = behindCfAccess "logs";

          sentry = {
            command = "npx";
            args = [
              "-y"
              "@sentry/mcp-server@latest"
              "--disable-skills=seer"
            ];
            env = {
              SENTRY_HOST = "sentry.k8s.alifnasiya.uz";
              SENTRY_AUTH_TOKEN.file = config.sops.secrets.sentryAccessToken.path;
            };
          };

          # Figma's remote server; authenticates via OAuth from /mcp, no token in the config.
          figma.url = "https://mcp.figma.com/mcp";

          higgsfield.url = "https://mcp.higgsfield.ai/mcp";

          github = {
            command = lib.getExe pkgs.github-mcp-server;
            args = ["stdio"];
            env = {
              GITHUB_PERSONAL_ACCESS_TOKEN.file = config.sops.secrets.githubToken.path;
            };
          };
        };
      };
    };
  };
}
