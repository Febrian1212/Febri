#!/data/data/com.termux/files/usr/bin/bash
# Termux Setup - Febri Seramby

# Password untuk instal
HASH="d082e7c17d9ddbf0fab244529d7d439b60e725347677497d3aded7b3d830e86e"
read_pw() {
  pw=""
  printf "Password instal: "
  while IFS= read -rsn1 c; do
    [ -z "$c" ] && break
    if [ "$c" = $'\x7f' ]; then
      [ -n "$pw" ] && { pw="${pw%?}"; printf '\b \b'; }
    else
      pw+="$c"; printf '*'
    fi
  done
  echo
}
ok=0
for t in 1 2 3; do
  read_pw
  if [ "$(printf %s "$pw" | sha256sum | cut -d' ' -f1)" = "$HASH" ]; then
    ok=1; break
  fi
  echo "Password salah ($t/3)"
done
[ "$ok" = 1 ] || { echo "Instal dibatalkan."; exit 1; }

# Ganti mirror (hindari error 429 dari mirror lama)
echo "deb https://packages-cf.termux.dev/apt/termux-main stable main" > "$PREFIX/etc/apt/sources.list"
if ! pkg update -y; then
  echo "Update gagal, pilih mirror manual..."
  termux-change-repo
  pkg update -y
fi

pkg install figlet -y
cp ~/.bashrc ~/.bashrc.backup
mkdir -p ~/.termux
printf "background=#000000\nforeground=#ffffff\ncursor=#ffffff\n" > ~/.termux/colors.properties
touch ~/.termux/termux.properties
sed -i '/^terminal-cursor-style/d' ~/.termux/termux.properties
echo "terminal-cursor-style = bar" >> ~/.termux/termux.properties
termux-reload-settings

cat > ~/dragon_art.txt << 'EOF1'
  ##                              ##
  ####                          ####
   #####                      #####
    ######   ############   ######
     ###########################
      ####  ##  ####  ##  ####
      ####  ##  ####  ##  ####
       ##########  ##########
        ######################
         ####  ########  ####
          ##    ######    ##
           #   ##    ##   #
               #      #
EOF1

cat > ~/dragon.sh << 'EOF2'
colors=(196 197 199 165 129 63 39 33)
pola="12111211"
len=${#pola}
n=$(wc -l < ~/dragon_art.txt)
i=0
m=0
while IFS= read -r line; do
  c=${colors[$((i*8/n))]}
  out=""
  for ((k=0;k<${#line};k++)); do
    ch="${line:k:1}"
    if [ "$ch" = "#" ]; then
      ch="${pola:$((m%len)):1}"
      m=$((m+1))
    fi
    out+="$ch"
  done
  printf "\e[1;38;5;%sm%s\e[0m\n" "$c" "$out"
  i=$((i+1))
done < ~/dragon_art.txt
EOF2

cat > ~/name.sh << 'EOF3'
colors=(196 197 199 165 129 63 39 33)
i=0
figlet -f big FEBRI | while IFS= read -r line; do
  printf "\e[1;38;5;%sm%s\e[0m\n" "${colors[$i]}" "$line"
  i=$((i+1))
done
EOF3

cat > ~/.bashrc << 'EOF4'
banner() {
  bash ~/dragon.sh
  bash ~/name.sh
  echo -e "\e[1;37m   by Febri Seramby\e[0m"
}
BANNER_H=0
set_region() {
  local rows
  rows=$(tput lines)
  if [ $((rows - BANNER_H)) -ge 8 ]; then
    printf '\e7\e[%d;%dr\e8' $((BANNER_H + 1)) "$rows"
  else
    printf '\e7\e[r\e8'
  fi
}
clear() {
  local out
  command clear
  printf '\e[r'
  out=$(banner)
  printf '%s\n' "$out"
  BANNER_H=$(printf '%s\n' "$out" | wc -l)
  set_region
  printf '\e[%d;1H' $((BANNER_H + 1))
}
trap set_region WINCH
clear
PS1='\[\e[6 q\]\[\033[1;31m\]┌──(\[\033[1;32m\]febri㉿termux\[\033[1;31m\])+[\[\033[1;31m\]+\[\033[1;31m\]]\n\[\033[1;31m\]└──\[\033[1;31m\](\[\033[1;37m\]'
EOF4

source ~/.bashrc
