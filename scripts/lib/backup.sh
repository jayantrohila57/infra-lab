create_backup() {
  local backup

  backup=$(mktemp -d "infra/backups/$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")

  tar -czf "$backup/data.tar.gz" -C infra data

  (
    cd "$backup"

    if command -v sha256sum >/dev/null; then
      sha256sum data.tar.gz > checksum.sha256
    else
      shasum -a 256 data.tar.gz > checksum.sha256
    fi
  )

  echo "Backup created: $backup"
}