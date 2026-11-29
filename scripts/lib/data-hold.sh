# shellcheck shell=bash
# Stop and start Compose services that hold the infra/data volume (from INFRA_DATA_HOLD_SERVICES).

_data_hold_services() {
  local raw="${INFRA_DATA_HOLD_SERVICES:-}"
  raw="${raw//[[:space:]]/}"
  [[ -n "$raw" ]] || return 0

  local IFS=','
  local -a svcs=()
  read -r -a svcs <<<"$raw"
  printf '%s\n' "${svcs[@]}"
}

stop_data_hold_services() {
  mapfile -t svcs < <(_data_hold_services)
  [[ ${#svcs[@]} -gt 0 && -n "${svcs[0]}" ]] || return 0
  "${compose[@]}" stop -t 30 "${svcs[@]}"
}

start_data_hold_services() {
  mapfile -t svcs < <(_data_hold_services)
  [[ ${#svcs[@]} -gt 0 && -n "${svcs[0]}" ]] || return 0
  "${compose[@]}" up -d --wait "${svcs[@]}"
}

recreate_data_hold_services() {
  mapfile -t svcs < <(_data_hold_services)
  [[ ${#svcs[@]} -gt 0 && -n "${svcs[0]}" ]] || return 0
  "${compose[@]}" up -d --force-recreate --wait "${svcs[@]}"
}