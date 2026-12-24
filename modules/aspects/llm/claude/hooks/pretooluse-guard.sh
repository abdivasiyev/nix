input=$(cat)
tool=$(jq -r '.tool_name // empty' <<<"$input")

deny() {
  echo "Blocked by the ~/.claude PreToolUse guard: $1. This block is final; do not rephrase the command to get around it. If the user needs it, hand them the command to run themselves." >&2
  exit 2
}

ask() {
  jq -n --arg reason "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "ask", permissionDecisionReason: $reason}}'
  exit 0
}

matches() {
  grep -Eq -- "$1" <<<"$cmd"
}

case "$tool" in
Bash)
  cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
  cwd=$(jq -r '.cwd // empty' <<<"$input")

  matches '\bkubectl\b[^|;&]*\b(get|describe|edit)\b[^|;&]*[[:space:]]secrets?([[:space:]/]|$)' &&
    deny "reading Kubernetes secrets"
  matches '\baws\b[^|;&]*\bsecretsmanager\b[^|;&]*\bget-secret-value\b' &&
    deny "reading AWS Secrets Manager values"
  matches '\baws\b[^|;&]*\bssm\b[^|;&]*\bget-parameters?(-by-path)?\b[^|;&]*--with-decryption' &&
    deny "decrypting SSM parameters"
  matches '\bvault\b[^|;&]*\b(read|kv[[:space:]]+get)\b' &&
    deny "reading Vault secrets"
  matches '\bsops\b[^|;&]*[[:space:]](-d|--decrypt|decrypt|exec-env|exec-file)\b' &&
    deny "decrypting a sops file"
  matches '\b(bw|rbw)[[:space:]]+get\b' &&
    deny "reading Vaultwarden items"
  if matches 'sops-nix/secrets|/secrets\.d/' &&
    ! grep -Eq '^[[:space:]]*(ls|stat|test|readlink)[[:space:]][^|;&`$]*$' <<<"$cmd"; then
    deny "touching decrypted sops-nix secrets (only ls/stat/test/readlink are allowed)"
  fi

  matches '\bgit\b[^|;&]*(--no-verify\b|core\.hooksPath)' &&
    deny "skipping git hooks"
  matches '\bgit\b[^|;&]*\bcommit\b[^|;&]*[[:space:]]-[a-zA-Z]*n[a-zA-Z]*([[:space:]]|$)' &&
    deny "git commit -n (--no-verify)"
  matches '\bgit\b[^|;&]*\b(add|stage)\b[^|;&]*[[:space:]](\.|:/|\*|--all|-[a-zA-Z]*A[a-zA-Z]*)([[:space:]]|$)' &&
    deny "broad git add; stage files by name"
  if matches '\bgit\b[^|;&]*\bpush\b' &&
    matches '\bgit\b[^|;&]*\bpush\b[^|;&]*([[:space:]](--force|--force-with-lease|--force-if-includes)\b|[[:space:]]-[a-zA-Z]*f[a-zA-Z]*([[:space:]]|$)|[[:space:]]\+[^[:space:]])'; then
    branch=$(git -C "${cwd:-.}" branch --show-current 2>/dev/null || true)
    if matches '[[:space:]:+](main|master|develop)([[:space:]]|$)' || [[ $branch =~ ^(main|master|develop)$ ]]; then
      deny "force-push to main, master or develop"
    fi
  fi
  ;;
Write | Edit)
  path=$(jq -r '.tool_input.file_path // empty' <<<"$input")

  [[ $path =~ \.(bak|orig|rej)$|~$ ]] &&
    deny "backup copy ($path); temporary files go in the session scratchpad"
  if [[ $path == */.claude/* && $path != "$HOME/.claude/"* ]]; then
    ask "Writing into a project .claude/ directory ($path). Allow only if the task asked for it."
  fi
  ;;
esac

exit 0
