#!/usr/bin/env sh
set -eu

STAMP="$(date +%Y%m%d-%H%M%S)"
PAYLOAD_URL="https://raw.githubusercontent.com/oshevki/proremont-timeweb-payload/main/proremont-core-static-deploy.tar.gz"
TMP_DIR="${TMPDIR:-/tmp}/proremont-deploy-${STAMP}"
ARCHIVE="${TMP_DIR}/payload.tar.gz"
LOG_FILE="${HOME}/proremont-codex-deploy.log"

log() {
  printf '%s %s\n' "$(date -Iseconds)" "$*" >> "$LOG_FILE"
}

find_site_root() {
  for dir in \
    "$HOME/proremont.co.il/public_html" \
    "$HOME/proremont.co.il" \
    "$HOME/neshkola/proremont.co.il" \
    "$HOME/neshkola/proremont.co.il/public_html" \
    "$HOME/public_html" \
    "$HOME/htdocs/proremont.co.il"
  do
    if [ -d "$dir" ]; then
      printf '%s\n' "$dir"
      return 0
    fi
  done

  found="$(find "$HOME" -maxdepth 4 -type f -name index.html -exec grep -Il 'ProRemont' {} \; 2>/dev/null | head -n 1 || true)"
  if [ -n "$found" ]; then
    dirname "$found"
    return 0
  fi

  return 1
}

download() {
  url="$1"
  dest="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$dest"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$dest" "$url"
  else
    log "ERROR: curl/wget not available"
    return 1
  fi
}

main() {
  log "START deploy ${STAMP}"
  mkdir -p "$TMP_DIR"
  site_root="$(find_site_root)"
  log "SITE_ROOT ${site_root}"

  backup_dir="${site_root}/.codex-backup-${STAMP}"
  mkdir -p "$backup_dir"
  for item in .htaccess index.html styles.css script.js ai-estimator.html ai-estimator.css ai-estimator.js crm-admin.html crm-admin.css crm-admin.js robots.txt sitemap.xml; do
    if [ -e "${site_root}/${item}" ]; then
      cp -p "${site_root}/${item}" "${backup_dir}/${item}"
    fi
  done

  download "$PAYLOAD_URL" "$ARCHIVE"
  tar -xzf "$ARCHIVE" -C "$site_root"
  printf 'deployed_at=%s\nsite_root=%s\n' "$(date -Iseconds)" "$site_root" > "${site_root}/codex-deploy-ok.txt"
  rm -rf "$TMP_DIR"
  log "DONE deploy ${STAMP}"
}

main "$@"
