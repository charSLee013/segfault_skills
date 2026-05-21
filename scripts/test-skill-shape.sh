#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_file() {
  [[ -f "$1" ]] || fail "expected file: $1"
}

assert_not_file() {
  [[ ! -e "$1" ]] || fail "expected removed path: $1"
}

assert_contains() {
  local pattern="$1"
  local file="$2"
  rg -q "$pattern" "$file" || fail "expected '$pattern' in $file"
}

assert_not_contains_anywhere() {
  local pattern="$1"
  shift
  if rg -n "$pattern" "$@"; then
    fail "unexpected deprecated advanced networking content"
  fi
}

assert_file skills/segfault-advanced/SKILL.md
assert_file skills/segfault-advanced/references/01-session-maintenance.md
assert_file skills/segfault-advanced/checklists/first-login-and-reconnect.md
assert_file skills/segfault-advanced/checklists/long-running-task-survival.md
assert_file skills/segfault-advanced/checklists/upload-and-run-python.md
assert_file skills/segfault-advanced/checklists/upload-and-run-node.md

assert_not_file skills/segfault-advanced/references/02-reverse-port.md
assert_not_file skills/segfault-advanced/references/03-cloudflared.md
assert_not_file skills/segfault-advanced/references/04-wireguard.md
assert_not_file skills/segfault-advanced/references/05-gsocket.md
assert_not_file skills/segfault-advanced/checklists/publish-web-service.md

assert_file skills/segfault-advanced/scripts/list-segfault-hosts
assert_file skills/segfault-advanced/scripts/segfault-bootstrap
assert_file skills/segfault-advanced/scripts/segfault-keepalive-tmux
assert_file skills/segfault-advanced/scripts/segfault-deploy-run

assert_contains 'Host segfault-\*' skills/segfault-advanced/SKILL.md
assert_contains '~/.ssh/config' skills/segfault-advanced/SKILL.md
assert_contains 'SetEnv SECRET' skills/segfault-advanced/SKILL.md
assert_contains '/config/self/limits' skills/segfault-advanced/SKILL.md
assert_contains '/sec/work' skills/segfault-advanced/SKILL.md
assert_contains '/sec/logs' skills/segfault-advanced/SKILL.md
assert_contains 'tmux' skills/segfault-advanced/SKILL.md
assert_contains 'Do not use masscan' skills/segfault-advanced/references/01-session-maintenance.md
assert_contains 'curl-impersonate' skills/segfault-advanced/references/01-session-maintenance.md
assert_contains 'CloakBrowser' skills/segfault-advanced/SKILL.md
assert_contains 'CloakBrowser' skills/segfault-advanced/references/01-session-maintenance.md
assert_contains 'CloakBrowser' README.md
assert_contains 'heavy optional fallback' skills/segfault-advanced/SKILL.md
assert_contains 'heavy optional fallback' skills/segfault-advanced/references/01-session-maintenance.md
assert_contains 'heavy optional fallback, not the default path' README.md
assert_contains 'cloaktest' skills/segfault-advanced/references/01-session-maintenance.md
assert_contains '127\.0\.0\.1:9222' skills/segfault-advanced/references/01-session-maintenance.md

assert_not_contains_anywhere 'WireGuard|GSocket|cloudflared|reverse port|SOCKS' \
  README.md skills/segfault-advanced

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

cat >"$tmp_dir/transcript.txt" <<'EOF'
cat >~/.ssh/id_sf-lsd-segfault-net <<'__EOF__'
-----BEGIN OPENSSH PRIVATE KEY-----
test-key
-----END OPENSSH PRIVATE KEY-----
__EOF__
cat >>~/.ssh/config <<'__EOF__'
host uniqueprimary
    User root
    HostName lsd.segfault.net
    IdentityFile ~/.ssh/id_sf-lsd-segfault-net
    SetEnv SECRET=TESTSECRET123
__EOF__
SECRET            : TESTSECRET123 <<<  WRITE THIS DOWN  <<<
EOF

skills/segfault-advanced/scripts/segfault-bootstrap \
  --from-transcript "$tmp_dir/transcript.txt" \
  --ssh-config "$tmp_dir/config" \
  --identity-dir "$tmp_dir/keys" \
  segfault-primary >/dev/null

assert_contains '^Host segfault-primary$' "$tmp_dir/config"
assert_contains 'HostName lsd.segfault.net' "$tmp_dir/config"
assert_contains 'SetEnv SECRET=TESTSECRET123' "$tmp_dir/config"
assert_file "$tmp_dir/keys/id_sf-lsd-segfault-net"

skills/segfault-advanced/scripts/list-segfault-hosts \
  --ssh-config "$tmp_dir/config" \
  --names-only >"$tmp_dir/hosts"
assert_contains '^segfault-primary$' "$tmp_dir/hosts"

mkdir -p "$tmp_dir/fake-bin" "$tmp_dir/local-task"
cat >"$tmp_dir/fake-bin/ssh" <<'EOF'
#!/usr/bin/env bash
printf 'ssh %q\n' "$@" >>"$FAKE_CALLS"
EOF
cat >"$tmp_dir/fake-bin/rsync" <<'EOF'
#!/usr/bin/env bash
printf 'rsync %q\n' "$@" >>"$FAKE_CALLS"
EOF
chmod +x "$tmp_dir/fake-bin/ssh" "$tmp_dir/fake-bin/rsync"
FAKE_CALLS="$tmp_dir/calls" PATH="$tmp_dir/fake-bin:$PATH" \
  skills/segfault-advanced/scripts/segfault-deploy-run \
    segfault-primary "$tmp_dir/local-task" shape-test './run.sh' >/dev/null
assert_contains '/sec/work/shape-test' "$tmp_dir/calls"
assert_contains '/sec/logs/shape-test.log' "$tmp_dir/calls"
assert_contains 'tmux' "$tmp_dir/calls"

install_dir="$tmp_dir/install/segfault-advanced"
bash scripts/install-skill.sh codex "$install_dir" >/dev/null
find "$install_dir" -type f -print | sed "s#^$install_dir/##" | sort >"$tmp_dir/install-files-1"
bash scripts/install-skill.sh codex "$install_dir" >/dev/null
find "$install_dir" -type f -print | sed "s#^$install_dir/##" | sort >"$tmp_dir/install-files-2"
cmp "$tmp_dir/install-files-1" "$tmp_dir/install-files-2" >/dev/null || fail "installer is not idempotent for repeated target"
assert_file "$install_dir/SKILL.md"
assert_file "$install_dir/scripts/list-segfault-hosts"

echo "skill shape tests passed"
