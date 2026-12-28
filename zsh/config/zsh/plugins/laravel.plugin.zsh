command -v php &>/dev/null || return 0

alias art="php artisan"
alias artm="art migrate"
alias artr="art route:list"

artc() {
  php artisan clear-compiled \
    && php artisan cache:clear \
    && php artisan route:clear \
    && php artisan config:clear \
    && php artisan view:clear
  command -v composer &>/dev/null && composer dump-autoload
}
