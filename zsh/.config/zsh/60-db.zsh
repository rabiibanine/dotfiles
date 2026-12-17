# `db` helper for $DOTFILES/databases (see docs/usage.md).
#
# Works from any directory.
# Every command it runs is printed first (lines starting with "+"), so you
# always see the exact docker command behind each shortcut.
#
#   db up <postgres|oracle>     start an engine
#   db down <postgres|oracle>   stop it (data stays in its volume)
#   db status                   show database containers
#   db logs <postgres|oracle>   follow logs
#   db psql [dbname]            psql inside the postgres container
#   db sql [user]               sqlplus inside the oracle container (XEPDB1), prompts for password
#   db help                     this list, plus what each one expands to

# Print a command (shell-quoted) with a leading "+", then run it.
_db_run() {
  print -r -- "+ ${(j: :)${(@q-)@}}"
  "$@"
}

db() {
  local dir="${DOTFILES:-$HOME/projects/dotfiles}/databases"
  local action="${1:-help}" engine="${2:-}"
  local dc=(docker compose -f "$dir/compose.yaml")

  case "$action" in
    up|down|logs)
      case "$engine" in
        postgres|oracle) ;;
        *) echo "usage: db $action <postgres|oracle>"; return 1 ;;
      esac
      case "$action" in
        up)   _db_run "${dc[@]}" --profile "$engine" up -d ;;
        down) _db_run "${dc[@]}" --profile "$engine" down ;;
        logs) _db_run "${dc[@]}" --profile "$engine" logs -f "$engine" ;;
      esac
      ;;
    status|ps)
      _db_run "${dc[@]}" --profile postgres --profile oracle ps
      ;;
    psql)
      local dbargs=()
      [[ -n "$engine" ]] && dbargs=(-d "$engine")   # 2nd word = database name here
      # $POSTGRES_USER is expanded INSIDE the container, so it always matches .env
      _db_run "${dc[@]}" exec postgres sh -c 'exec psql -U "$POSTGRES_USER" "$@"' psql "${dbargs[@]}"
      ;;
    sql)
      _db_run "${dc[@]}" exec oracle sqlplus "${engine:-system}@//localhost/XEPDB1"
      ;;
    help|*)
      cat <<HELP
db up <postgres|oracle>    docker compose -f $dir/compose.yaml --profile <engine> up -d
db down <postgres|oracle>  docker compose -f $dir/compose.yaml --profile <engine> down
db status                  docker compose -f $dir/compose.yaml --profile postgres --profile oracle ps
db logs <postgres|oracle>  docker compose -f $dir/compose.yaml --profile <engine> logs -f <engine>
db psql [dbname]           docker compose -f $dir/compose.yaml exec postgres psql -U \$POSTGRES_USER [-d dbname]
db sql [user]              docker compose -f $dir/compose.yaml exec oracle sqlplus <user>@//localhost/XEPDB1   (user defaults to system)
HELP
      [[ "$action" == help ]] || return 1
      ;;
  esac
}
