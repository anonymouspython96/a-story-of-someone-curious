#!/usr/bin/env bash
# =====================================================================
#  lab_linux_soc.sh — ITS ICT Piemonte · SOA · Defensive Security · Lab L02b
#  "Linux da zero — Primo turno al SOC"
#
#  Uso:   bash lab_linux_soc.sh             (prepara il lab: ATTENZIONE, cancella ~/lab/soc101)
#         bash lab_linux_soc.sh processi    (riavvia solo i processi "sospetti" della missione 9)
#
#  Crea ~/lab/soc101 con lo scenario personalizzato sul tuo numero
#  di registro e il programma di controllo ~/lab/soc101/controlla.sh
#  Solo ambiente di laboratorio: niente di quello che c'è qui è reale.
# =====================================================================
SALT="SOA-dic2026"

[ -n "$HOME" ] && [ -d "$HOME" ] || { echo "HOME non valida"; exit 1; }
LAB="$HOME/lab/soc101"

if [ -t 1 ]; then G=$'\e[1;32m'; Y=$'\e[1;33m'; R=$'\e[1;31m'; O=$'\e[38;5;208m'; B=$'\e[1m'; N0=$'\e[0m'
else G=""; Y=""; R=""; O=""; B=""; N0=""; fi

if [ "$(id -u)" -eq 0 ]; then
  echo "${R}Non lanciarmi con sudo: il lab va fatto con il tuo utente.${N0}"; exit 1
fi

# ---------------------------------------------------------------------
# Dati comuni (identici in chiavi_linux_soc.sh e nella console HTML)
# ---------------------------------------------------------------------
W1=(pinguino biscotto panzerotto tiramisu cannolo arancino bombolone
    gianduia focaccia grissino babba cassata zeppola crostata ciambella
    meringa sfogliata pandoro panettone cantucci amaretto bicerin
    farinata gelato granita torrone strudel brioche krapfen tigella)
W2=(Inverno2026 Juventus1897 Torino2006 Password123 Qwerty2026
    Admin2026 Mole1889 Gianduja99 Superga1949 Valentino55
    Bicerin42 Lingotto23 Dora2026 Po2026Torino Crocetta77
    Sabaudo1861 Cavour1810 Barolo2016 Nebbiolo88 Vermouth1786
    Bagnacauda3 Agnolotti7 Tajarin21 Fassona64 Grissino1679
    Pinguino007 Matrix1999 Hackerman42 Neo2026 Trinity101)
W3=(cyber_ninja pacchetto_ribelle bit_ninja root_dello_scoglio
    kernel_furioso shell_dorata byte_veloce sudo_supremo
    porta_chiusa log_parlante pinguino_ombra firewall_umano
    pacchetto_perso ping_infinito tcp_ostinato udp_ribelle
    dns_misterioso arp_bugiardo nmap_curioso grep_veggente
    chmod_magico cat_affamato tail_vigile awk_saggio
    pipe_infinita bash_eroico hash_segreto token_furtivo
    cookie_avvelenato syn_solitario)
U=(marco giulia luca sara matteo chiara davide elena simone federica
   andrea martina paolo alessia lorenzo valentina nicola francesca
   stefano ilaria giorgio silvia roberto beatrice fabio camilla
   enrico noemi tommaso aurora)
PORTS=(22 3389 445 23 3306 5900)
NOISEP=(21 25 53 80 135 139 1433 8080)

codice() { printf '%s' "$SALT:$1:$N" | sha256sum | cut -c1-6; }

calcola() {
  PW_CAPO="${W1[$(( (N*7) % 30 ))]}"
  PW_ADMIN="${W2[$(( (N*11) % 30 ))]}"
  FLAG="${W3[$(( (N*13) % 30 ))]}"
  UTENTE="${U[$(( (N*17) % 30 ))]}"
  NREPORT=$(( 5 + (N*4) % 9 ))
  BOSS_IP="203.0.113.$(( 100 + N ))"
  TOP_PORT="${PORTS[$(( N % 6 ))]}"
  BOSS_DROP=$(( 40 + N ))
  NOISE_DROP=$(( 75 + (N*5) % 20 ))
  ACC=$(( 150 + (N*9) % 50 ))
  DROPS=$(( BOSS_DROP + NOISE_DROP ))
  RIGHE=$(( DROPS + ACC ))
  PORTA_BD=$(( 8100 + N ))
  C_AGENTE="$(codice agente)"
  C_CHIAVE="$(codice chiave)"
  C_MINER="$(codice miner)"
  VITTIMA="${U[$(( (N*23+5) % 30 ))]}"
  [ "$VITTIMA" = "$UTENTE" ] && VITTIMA="${U[$(( (N*23+6) % 30 ))]}"
  FAILS=$(( 20 + (N*7) % 17 ))
}

avvia_processi() {
  pkill -u "$(id -un)" -f '^lab_cryptominer_' 2>/dev/null
  pkill -u "$(id -un)" -f '^lab_backdoor' 2>/dev/null
  sleep 0.3
  ( setsid nohup bash -c "exec -a lab_cryptominer_${C_MINER} sleep 86400" </dev/null >/dev/null 2>&1 & )
  if command -v python3 >/dev/null 2>&1; then
    mkdir -p "$LAB/.backdoor_www"
    echo "Ciao hacker. Se leggi questo, la backdoor funziona. Ora chiudila." > "$LAB/.backdoor_www/index.html"
    ( cd "$LAB/.backdoor_www" || exit; setsid nohup bash -c "exec -a lab_backdoor python3 -m http.server ${PORTA_BD} --bind 127.0.0.1" </dev/null >/dev/null 2>&1 & )
  else
    echo "${Y}python3 non trovato: la backdoor della missione 9 non parte (sudo apt install -y python3).${N0}"
  fi
}

# ---------------------------------------------------------------------
# numero di registro
# ---------------------------------------------------------------------
N="${LAB_N:-}"
if [ -z "$N" ]; then
  printf "${O}${B}Numero di registro (1-30): ${N0}"; read -r N
fi
if ! [[ "$N" =~ ^[0-9]+$ ]]; then echo "${R}Numero non valido.${N0}"; exit 1; fi
N=$((10#$N))
if [ "$N" -lt 1 ] || [ "$N" -gt 30 ]; then echo "${R}Il numero deve essere tra 1 e 30.${N0}"; exit 1; fi
calcola

if [ "${1:-}" = "processi" ]; then
  [ -d "$LAB" ] || { echo "${R}Il lab non esiste ancora: lancia prima  bash lab_linux_soc.sh${N0}"; exit 1; }
  if [ -f "$LAB/.numero" ] && [ "$(cat "$LAB/.numero")" != "$N" ]; then
    echo "${R}Il lab è stato creato con il numero $(cat "$LAB/.numero"), non $N.${N0}"; exit 1
  fi
  avvia_processi; echo "${G}Processi della missione 9 riavviati.${N0}"; exit 0
fi

if [ "${LAB_YES:-}" != "1" ]; then
  printf "Hai inserito ${B}%s${N0}. È corretto? [s/n] " "$N"; read -r ok
  case "$ok" in s|S|si|SI|sì) ;; *) echo "Annullato."; exit 1;; esac
  if [ -d "$LAB" ]; then
    printf "${Y}ATTENZIONE:${N0} ~/lab/soc101 esiste già. Se continui, il lavoro fatto viene CANCELLATO. Continuo? [s/n] "
    read -r ok
    case "$ok" in s|S|si|SI|sì) ;; *) echo "Annullato: niente è stato toccato."; exit 1;; esac
  fi
fi

# ---------------------------------------------------------------------
# costruzione dello scenario
# ---------------------------------------------------------------------
pkill -u "$(id -un)" -f '^lab_cryptominer_' 2>/dev/null
pkill -u "$(id -un)" -f '^lab_backdoor' 2>/dev/null
[ -d "$LAB/segreto" ] && chmod -R u+rwx "$LAB/segreto" 2>/dev/null
rm -rf "$LAB"
mkdir -p "$LAB"/{ufficio/{scrivania,cassetto,archivio},server/{etc/conf.d,log,backup/vecchi/vecchissimi},cestino,segreto,script,.white_rabbit/.tana}
echo "$N" > "$LAB/.numero"

# --- missione 1: LEGGIMI --------------------------------------------
{
cat <<'EOF'
  ____   ___   ____   ___ _____ ____
 / ___| / _ \ / ___| |_ _|_   _/ ___|
 \___ \| | | | |      | |  | | \___ \
  ___) | |_| | |___   | |  | |  ___) |
 |____/ \___/ \____| |___| |_| |____/

  Benvenuto/a al primo turno nel SOC dell'ITS, analista.
EOF
echo
echo "  Numero di registro : $N"
echo "  Codice agente      : $C_AGENTE      <-- questa è la risposta R1"
echo
cat <<'EOF'
  Il tuo primo turno: stanotte il SIEM della scuola ha fatto scattare
  un allarme. Il firewall ha bloccato un sacco di traffico, qualcuno ha
  provato a entrare via SSH e c'è persino un processo sospetto.
  Il capo turno è in ferie (ovviamente). Tocca a te.

  Regole del SOC Lab:
   1. Si lavora solo dentro ~/lab/soc101
   2. Prima di cancellare, si legge. Prima di eseguire, si legge.
   3. Se qualcosa sembra troppo facile... controlla i file nascosti.

  Ti guida la console HTML. Buona caccia.
EOF
for _ in $(seq 1 40); do echo; done
echo "  Hai scrollato fino in fondo. Brav* agente. EGG{leggi_fino_in_fondo}"
} > "$LAB/LEGGIMI.txt"

# --- missione 2: file nascosti --------------------------------------
cat > "$LAB/ufficio/scrivania/promemoria.txt" <<EOF
PROMEMORIA DEL CAPO
- comprare il caffè per il SOC (URGENTE: un SOC senza caffè è un DoS)
- cambiare la password (prima o poi)
- non lasciare la password nel cassetto
- (l'ho lasciata nel cassetto)
EOF
echo "Qui non c'è niente. Proprio niente. Prova con ls -a." > "$LAB/ufficio/cassetto/vuoto.txt"
echo "$PW_CAPO" > "$LAB/ufficio/cassetto/.password_del_capo.txt"
cat > "$LAB/ufficio/scrivania/.bash_history_del_capo" <<'EOF'
ls
cd ..
cd ..
cd ..
help
come si esce da vim
:q
:q!
:wq
perché non esce
sudo esci
sudo per favore esci
EOF
echo "EGG{chi_legge_la_history_trova_tesori}" >> "$LAB/ufficio/scrivania/.bash_history_del_capo"
echo "EGG{spazi_nei_nomi}  (complimenti: hai usato le virgolette o il backslash)" > "$LAB/ufficio/non aprirmi.txt"

# --- missione 3: contare --------------------------------------------
for i in $(seq 1 "$NREPORT"); do
  printf "Report n.%02d — tutto tranquillo. Forse.\n" "$i" > "$LAB/ufficio/archivio/report_$(printf '%02d' "$i").txt"
done

# --- missione 4: creare/copiare/spostare/cancellare ----------------
for i in 1 2 3 4; do echo "spazzatura $i" > "$LAB/cestino/spazzatura_$i.tmp"; done
echo "Sono un virus finto. Spostami in quarantena, non cancellarmi: servo come prova." > "$LAB/cestino/virus_finto.exe"
echo "Questo file NON va cancellato. È la prova che hai letto prima di usare rm." > "$LAB/cestino/NON_CANCELLARMI.txt"

# --- missione 5 e 10: auth.log (brute force SSH) -------------------
{
  t=3600   # secondi dalla mezzanotte
  ts() { printf "Dec 10 %02d:%02d:%02d" $(( t/3600 )) $(( (t/60)%60 )) $(( t%60 )); }
  pid=2100
  rumore() { # $1 = quante righe di rumore
    local i ip
    for i in $(seq 1 "$1"); do
      t=$(( t + 37 + (i*53) % 240 )); pid=$(( pid + 3 ))
      ip="198.51.100.$(( (i*29 + N*3) % 200 + 20 ))"
      case $(( i % 4 )) in
        0) echo "$(ts) soc-its sshd[$pid]: Failed password for invalid user admin from $ip port $(( 40000 + i*91 )) ssh2" ;;
        1) echo "$(ts) soc-its sshd[$pid]: Failed password for root from $ip port $(( 41000 + i*67 )) ssh2" ;;
        2) echo "$(ts) soc-its CRON[$pid]: pam_unix(cron:session): session opened for user root(uid=0) by (uid=0)" ;;
        3) echo "$(ts) soc-its sshd[$pid]: Connection closed by $ip port $(( 42000 + i*13 )) [preauth]" ;;
      esac
    done
  }
  rumore 18
  # l'attacco: tanti tentativi rapidi dallo stesso IP sullo stesso utente
  t=$(( 7800 + N*11 ))
  for i in $(seq 1 "$FAILS"); do
    t=$(( t + 2 + i % 3 )); pid=$(( pid + 1 ))
    echo "$(ts) soc-its sshd[$pid]: Failed password for $VITTIMA from $BOSS_IP port $(( 50000 + i*7 )) ssh2"
  done
  t=$(( t + 4 )); pid=$(( pid + 1 ))
  echo "$(ts) soc-its sshd[$pid]: Accepted password for $VITTIMA from $BOSS_IP port $(( 50000 + FAILS*7 + 7 )) ssh2"
  echo "$(ts) soc-its sshd[$pid]: pam_unix(sshd:session): session opened for user $VITTIMA(uid=1$(printf '%03d' "$N")) by (uid=0)"
  t=$(( t + 95 ))
  echo "$(ts) soc-its sudo:   $VITTIMA : TTY=pts/0 ; PWD=/home/$VITTIMA ; USER=root ; COMMAND=/usr/bin/cat /etc/shadow"
  t=$(( t + 600 ))
  rumore 14
  t=$(( 8*3600 + 15*60 )); pid=$(( pid + 7 ))
  echo "$(ts) soc-its sshd[$pid]: Accepted password for capo from 10.10.0.2 port 50001 ssh2"
  t=$(( t + 1200 ))
  rumore 6
  echo "Dec 10 23:59:59 soc-its sshd[4242]: Accepted password for $UTENTE from 10.10.0.$N port 51515 ssh2"
} > "$LAB/server/log/auth.log"

# --- missione 6: grep e find ----------------------------------------
cfg() { # nome, contenuto aggiuntivo
  {
    echo "# file di configurazione $1 — server SOC ITS"
    echo "porta = $(( 1000 + ${#1} * 37 ))"
    echo "log_level = info"
    echo "timeout = 30"
    [ -n "${2:-}" ] && echo "$2"
    echo "# fine"
  } > "$LAB/server/etc/conf.d/$1.conf"
}
for n in web mail dns vpn backup stampanti badge wifi telecamere caffe; do cfg "$n"; done
cfg database "admin_password = $PW_ADMIN"
cfg macchinetta_caffe "Password = solo_per_il_caffe   # non è questa quella che cerchi"
echo "allow_root_login = no" > "$LAB/server/etc/sshd_finto.conf"
echo "La chiave è il nome di questo file (senza 'chiave_' e senza '.key')." > "$LAB/server/backup/vecchi/vecchissimi/chiave_${C_CHIAVE}.key"
echo "Esca. La chiave vera è più in profondità." > "$LAB/server/backup/chiave_falsa.txt"

# --- missione 3 e 7: firewall.log ---------------------------------
awk -v N="$N" -v BIP="$BOSS_IP" -v TP="$TOP_PORT" -v BD="$BOSS_DROP" -v ND="$NOISE_DROP" -v AC="$ACC" \
    -v NP="${NOISEP[*]}" 'BEGIN{
  srand(N); split(NP, P, " "); n=0
  for(i=0;i<BD;i++){ L[n++]=sprintf("DROP IN=eth0 OUT= SRC=%s DST=10.10.0.5 PROTO=TCP SPT=%d DPT=%d", BIP, 40000+i*13, TP) }
  for(i=0;i<ND;i++){ ip=sprintf("198.51.100.%d", 10+(i%15)*11); L[n++]=sprintf("DROP IN=eth0 OUT= SRC=%s DST=10.10.0.5 PROTO=TCP SPT=%d DPT=%d", ip, 30000+i*7, P[(i%8)+1]) }
  for(i=0;i<AC;i++){ L[n++]=sprintf("ACCEPT IN=eth1 OUT=eth0 SRC=10.10.0.%d DST=93.184.%d.%d PROTO=TCP SPT=%d DPT=443", 20+(i%40), i%5, 10+(i%90), 50000+i) }
  for(i=n-1;i>0;i--){ j=int(rand()*(i+1)); t=L[i]; L[i]=L[j]; L[j]=t }
  s=7200
  for(i=0;i<n;i++){ s+=1+int(rand()*30); h=int(s/3600)%24; m=int(s/60)%60; x=s%60
    printf "Dec 10 %02d:%02d:%02d fw-its kernel: [%d.%03d] %s\n", h, m, x, s, int(rand()*1000), L[i] }
}' > "$LAB/server/log/firewall.log"

# --- missione 8: permessi -------------------------------------------
cat > "$LAB/segreto/flag.txt" <<EOF
FLAG{$FLAG}
(la risposta R9 è solo la parte tra le graffe)
EOF
chmod 000 "$LAB/segreto"
cat > "$LAB/script/benvenuto.sh" <<'EOS'
#!/usr/bin/env bash
cat <<'ART'
        .--.
       |o_o |     ACCESSO CONSENTITO
       |:_/ |     Hai reso eseguibile uno script.
      //   \ \    Da grandi poteri derivano grandi
     (|     | )   responsabilità (e grandi chmod).
    /'\_   _/`\
    \___)=(___/
ART
touch "$(dirname "$0")/../.benvenuto_eseguito"
echo
echo "EGG{chmod_piu_x}"
EOS
chmod 644 "$LAB/script/benvenuto.sh"

# --- easter egg: il coniglio bianco ---------------------------------
echo "Segui il coniglio bianco... entra nella .tana" > "$LAB/.white_rabbit/LEGGIMI"
cat > "$LAB/.white_rabbit/.tana/.pillola_rossa" <<'EOF'
Hai preso la pillola rossa. Ora vedi quanto è profonda la tana del coniglio.
EGG{seguito_il_coniglio_bianco}
EOF
echo "Hai preso la pillola blu. Torna a dormire. Niente uova per te." > "$LAB/.white_rabbit/.tana/.pillola_blu"
cat > "$LAB/.sl_non_e_ls" <<'EOF'
Se scrivi "sl" invece di "ls" e hai installato il pacchetto sl... passa un treno.
EGG{ciuf_ciuf}
EOF

# --- missione 9: processi -------------------------------------------
avvia_processi

# --- controlla.sh ---------------------------------------------------
{
  echo "N=$N"
  echo "SALT=$SALT"
  echo "DROPS=$DROPS"
  echo "PORTA_BD=$PORTA_BD"
  cat <<'EOS'
#!/usr/bin/env bash
# controlla.sh — verifica le missioni che modificano qualcosa (4, 7, 8, 9, 11)
LAB="$HOME/lab/soc101"
if [ -t 1 ]; then G=$'\e[1;32m'; R=$'\e[1;31m'; Y=$'\e[1;33m'; O=$'\e[38;5;208m'; B=$'\e[1m'; Z=$'\e[0m'; else G=""; R=""; Y=""; O=""; B=""; Z=""; fi
codice() { printf '%s' "$SALT:$1:$N" | sha256sum | cut -c1-6; }
FATTE=0; TOT=0; OKP=1
inizia() { TOT=$((TOT+1)); OKP=1; printf "\n${O}${B}== %s ==${Z}\n" "$1"; }
prova()  { if eval "$2" >/dev/null 2>&1; then printf "  ${G}✔${Z} %s\n" "$1"; else printf "  ${R}✘${Z} %s\n" "$1"; [ -n "${3:-}" ] && printf "    ${Y}↳ %s${Z}\n" "$3"; OKP=0; fi; }
fine()   { if [ "$OKP" -eq 1 ]; then FATTE=$((FATTE+1)); printf "  ${G}${B}CODICE %s: %s${Z}  → scrivilo nella console\n" "$1" "$(codice "$1")"; else printf "  ${Y}Parte non completata: niente codice.${Z}\n"; fi; }

[ -d "$LAB" ] || { echo "Il lab non esiste: lancia prima bash lab_linux_soc.sh"; exit 1; }

M="$LAB/missione4"
inizia "MISSIONE 4 · creare, copiare, spostare, cancellare"
prova "esiste la cartella missione4" "[ -d '$M' ]" "mkdir ~/lab/soc101/missione4"
prova "missione4/appunti.txt contiene la parola hackerman" "grep -qi 'hackerman' '$M/appunti.txt'" "$( [ -f "$M/appunti.txt" ] && echo "contenuto attuale: $(head -c 80 "$M/appunti.txt")" || echo "il file non c'è: lo trovo altrove? $(find "$LAB" -name appunti.txt 2>/dev/null | head -1)")"
prova "promemoria.txt COPIATO in missione4" "[ -f '$M/promemoria.txt' ]" "cp ~/lab/soc101/ufficio/scrivania/promemoria.txt ~/lab/soc101/missione4/"
prova "l'originale di promemoria.txt è ancora sulla scrivania (copiare, non spostare)" "[ -f '$LAB/ufficio/scrivania/promemoria.txt' ]" "hai usato mv invece di cp? rilancia il lab o ricrealo"
prova "virus_finto.exe SPOSTATO in quarantena/" "[ -f '$LAB/quarantena/virus_finto.exe' ] && [ ! -e '$LAB/cestino/virus_finto.exe' ]" "mkdir ~/lab/soc101/quarantena e poi mv"
prova "i file .tmp del cestino sono stati cancellati" "! ls '$LAB'/cestino/*.tmp" "rm ~/lab/soc101/cestino/*.tmp"
prova "NON_CANCELLARMI.txt è ancora al suo posto" "[ -f '$LAB/cestino/NON_CANCELLARMI.txt' ]" "ops. rm non perdona: rilancia il lab e rifai le missioni"
fine K4

inizia "MISSIONE 7 · pipe e redirect"
F="$LAB/missione7/drop.txt"
prova "esiste missione7/drop.txt" "[ -f '$F' ]" "$(find "$LAB" -name drop.txt 2>/dev/null | head -1 | sed 's/^/trovato in: /')"
prova "contiene tutte le $DROPS righe DROP" "[ \$(grep -c 'DROP' '$F') -eq $DROPS ]" "$( [ -f "$F" ] && echo "ora ne contiene $(grep -c DROP "$F")" )"
prova "l'ultima riga contiene 'analizzato da' (aggiunta con >>)" "tail -n 1 '$F' | grep -qi 'analizzato da'" "echo \"analizzato da tuonome\" >> ~/lab/soc101/missione7/drop.txt"
prova "il file ha esattamente $DROPS + 1 righe (niente > al posto di >>)" "[ \$(wc -l < '$F') -eq $((DROPS+1)) ]" "$( [ -f "$F" ] && echo "righe attuali: $(wc -l < "$F")" )"
fine K7

inizia "MISSIONE 8 · permessi"
prova "la cartella segreto è di nuovo leggibile da te" "[ -r '$LAB/segreto' ] && [ -x '$LAB/segreto' ]" "chmod 700 ~/lab/soc101/segreto"
prova "benvenuto.sh è eseguibile" "[ -x '$LAB/script/benvenuto.sh' ]" "chmod +x ~/lab/soc101/script/benvenuto.sh"
prova "benvenuto.sh è stato eseguito" "[ -f '$LAB/.benvenuto_eseguito' ]" "~/lab/soc101/script/benvenuto.sh"
fine K8

inizia "MISSIONE 9 · processi e porte"
prova "il cryptominer finto non è più in esecuzione" "! pgrep -u \$(id -un) -f '^lab_cryptominer_'" "ps aux | grep lab_   poi   kill PID"
prova "la backdoor sulla porta $PORTA_BD è chiusa" "! ss -tln | grep -q ':$PORTA_BD '" "ss -tlnp | grep $PORTA_BD   poi   kill PID"
fine K9

inizia "MISSIONE 11 · i log veri della tua VM"
E="$LAB/missione11/evento.txt"
prova "esiste missione11/evento.txt" "[ -f '$E' ]" "$(find "$LAB" -name evento.txt 2>/dev/null | head -1 | sed 's/^/trovato in: /')"
prova "contiene il TUO evento SOC-LAB-$N letto da journalctl (tag soclab)" "grep -Eq 'soclab(\[[0-9]+\])?: .*SOC-LAB-$N([^0-9]|\$)' '$E'" "$( [ -f "$E" ] && echo "contenuto attuale: $(head -c 120 "$E")" )"
fine K11

printf "\n${O}${B}================ RIEPILOGO ================${Z}\n"
printf "  Numero %s · missioni verificate: ${B}%d su %d${Z}\n" "$N" "$FATTE" "$TOT"
[ "$FATTE" -eq "$TOT" ] && printf "  ${G}${B}Turno completato. Il SOC ti offre il caffè.${Z}\n"
printf "${O}${B}===========================================${Z}\n"
EOS
} > "$LAB/controlla.sh"
chmod 755 "$LAB/controlla.sh"

echo
echo "${G}${B}Lab pronto, analista $N.${N0}"
echo "  Cartella : ~/lab/soc101"
echo "  Primo passo: apri la console HTML e segui la missione 1."
echo "  Controllo : bash ~/lab/soc101/controlla.sh"
echo
