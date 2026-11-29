# Aliases
alias p="paru"
alias p-install="paru -S --needed --noconfirm"
alias p-provides="paru -F"
alias p-reinstall="paru -S --noconfirm"
alias p-remove="sudo pacman -Rcs"

p-autoremove() {
  [ -z "$(pacman -Qqtd)" ] && echo 'No orphans found.' && return 0
  paru -Rcs $(pacman -Qqtd)
}

p-list-installed() {
  [ -z "$1" ] && pacman -Q || pacman -Q | grep "$@"
}

p-list-updates() {
  paru -Sy
  pacman -Qu
}

p-rank-mirrors() {
  ! which reflector && sudo pacman -S --noconfirm reflector

  sudo reflector \
    --save /etc/pacman.d/mirrorlist \
    --protocol https \
    --country Argentina,Brazil,Chile \
    --age 24 \
    --fastest 5
}

p-recommended() {
  pacman -Qi "$@"
}

p-search() {
  [ "$1" != '-a' ] && pacman -Ss "$@" && return 0
  shift
  paru -Ss "$@"
}

p-upgrade() {
  #sudo pacman -Fy &> /dev/null
  [ "$1" = "--noconfirm" ] && paru -Syu --noconfirm && return 0
  [ -z "$1" ] && paru -Syu || paru -Sy --needed "$@"
}
