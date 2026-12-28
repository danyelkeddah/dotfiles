if command -v composer &>/dev/null; then
  alias comp="composer"
  alias ci="composer install"
fi

tp() {
  if [ -x ./vendor/bin/phpunit ]; then
    ./vendor/bin/phpunit "$@"
  elif command -v phpunit &>/dev/null; then
    phpunit "$@"
  else
    log_warn "phpunit is not installed (and ./vendor/bin/phpunit not found)"
    return 1
  fi
}

tpf() {
  tp --stop-on-failure "$@"
}
