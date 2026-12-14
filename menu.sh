#!/usr/bin/env bash
# ==============================================================================
# TermuxHiveBear - Menú interactivo / Interactive menu (ES/EN)
# ==============================================================================

export LD_LIBRARY_PATH="$PREFIX/lib:${LD_LIBRARY_PATH:-}"

MODELS_DIR="$HOME/.cache/hivebear/models"
STATE_DIR="$HOME/.config/hivebear"
STATE_FILE="$STATE_DIR/menu.conf"
DEFAULT_MODEL_FILE="qwen2.5-0.5b-instruct-q4_k_m.gguf"
DEFAULT_MODEL_URL="https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/$DEFAULT_MODEL_FILE"
COORDINATOR_URL="https://34-63-209-220.sslip.io"
MESH_PORT=7878

LANG_MODE="ES"
PC_ADDR=""

# ---- Colores ---------------------------------------------------------------
C_CYAN=$'\033[1;36m'; C_YEL=$'\033[1;33m'; C_BLUE=$'\033[1;34m'
C_GRN=$'\033[1;32m'; C_RED=$'\033[1;31m'; C_DIM=$'\033[2m'
C_WHT=$'\033[1;37m'; C_RST=$'\033[0m'

# ---- Utilidades ------------------------------------------------------------
# t "texto ES" "text EN"
t() { if [ "$LANG_MODE" = "ES" ]; then printf '%s' "$1"; else printf '%s' "$2"; fi; }
say() { echo -e "$(t "$1" "$2")"; }
ok()   { echo -e "${C_GRN}✅ $(t "$1" "$2")${C_RST}"; }
err()  { echo -e "${C_RED}❌ $(t "$1" "$2")${C_RST}"; }
info() { echo -e "${C_YEL}ℹ️  $(t "$1" "$2")${C_RST}"; }
pause() { echo ""; read -r -p "$(t ' Pulsa Enter para continuar...' ' Press Enter to continue...')" _; }
ask() { read -r -p " $(t "$1" "$2")" "$3"; }

hr() { echo -e "${C_BLUE}══════════════════════════════════════════════════════════${C_RST}"; }

load_state() {
    [ -f "$STATE_FILE" ] || return 0
    local k v
    while IFS='=' read -r k v; do
        case "$k" in
            LANG_MODE) [ "$v" = "EN" ] && LANG_MODE="EN" ;;
            PC_ADDR) PC_ADDR="$v" ;;
        esac
    done < "$STATE_FILE"
}

save_state() {
    mkdir -p "$STATE_DIR"
    printf 'LANG_MODE=%s\nPC_ADDR=%s\n' "$LANG_MODE" "$PC_ADDR" > "$STATE_FILE"
}

need_hivebear() {
    command -v hivebear >/dev/null 2>&1 && return 0
    err "No se encontró 'hivebear'. Ejecuta install.sh primero." "'hivebear' not found. Run install.sh first."
    return 1
}

list_models() { # llena LOCAL_MODELS
    LOCAL_MODELS=()
    [ -d "$MODELS_DIR" ] || return 1
    local f
    for f in "$MODELS_DIR"/*; do
        [ -f "$f" ] && LOCAL_MODELS+=("$(basename "$f")")
    done
    [ "${#LOCAL_MODELS[@]}" -gt 0 ]
}

print_models() {
    local i size
    for i in "${!LOCAL_MODELS[@]}"; do
        size=$(du -h "$MODELS_DIR/${LOCAL_MODELS[$i]}" | cut -f1)
        printf "  ${C_CYAN}%2d)${C_RST} %s ${C_DIM}(%s)${C_RST}\n" "$((i+1))" "${LOCAL_MODELS[$i]}" "$size"
    done
}

# pick_model -> deja la ruta en SELECTED_PATH; retorna 1 si se cancela
pick_model() {
    SELECTED_PATH=""
    if ! list_models; then
        info "No hay modelos. Descargando Qwen 2.5 0.5B..." "No models found. Downloading Qwen 2.5 0.5B..."
        download_default || return 1
        list_models || return 1
    fi
    echo ""
    say "📦 Modelos disponibles:" "📦 Available models:"
    print_models
    echo -e "  ${C_CYAN} 0)${C_RST} $(t 'Volver' 'Back')"
    local idx
    ask "Selecciona un modelo: " "Select a model: " idx
    if [[ "$idx" =~ ^[0-9]+$ ]] && [ "$idx" -ge 1 ] && [ "$idx" -le "${#LOCAL_MODELS[@]}" ]; then
        SELECTED_PATH="$MODELS_DIR/${LOCAL_MODELS[$((idx-1))]}"
        return 0
    fi
    return 1
}

download_default() {
    mkdir -p "$MODELS_DIR"
    curl -L -C - -o "$MODELS_DIR/$DEFAULT_MODEL_FILE" "$DEFAULT_MODEL_URL"
}

# ---- Banner ----------------------------------------------------------------
BANNER_ANIMATED=0
BEAR_ART=(
"   ▄█▀▀▀█▄▄▄▄▄█▀▀▀█▄   "
"   █▌ ▄▄▄     ▄▄▄ ▐█   "
"   ▀█ ▀█▀  ▲  ▀█▀ █▀   "
"    ▀█▄   ▐█▌   ▄█▀    "
"      ▀█▄ ▀▀▀ ▄█▀      "
"        ▀█▄▄▄█▀        "
)
# Letras 3D (estilo extruido). Cada letra: 6 filas.
declare -A GLYPH
GLYPH[H]="██╗  ██╗|██║  ██║|███████║|██╔══██║|██║  ██║|╚═╝  ╚═╝"
GLYPH[I]="██╗|██║|██║|██║|██║|╚═╝"
GLYPH[V]="██╗   ██╗|██║   ██║|██║   ██║|╚██╗ ██╔╝| ╚████╔╝ |  ╚═══╝  "
GLYPH[E]="███████╗|██╔════╝|█████╗  |██╔══╝  |███████╗|╚══════╝"
GLYPH[B]="██████╗ |██╔══██╗|██████╔╝|██╔══██╗|██████╔╝|╚═════╝ "
GLYPH[A]=" █████╗ |██╔══██╗|███████║|██╔══██║|██║  ██║|╚═╝  ╚═╝"
GLYPH[R]="██████╗ |██╔══██╗|██████╔╝|██╔══██╗|██║  ██║|╚═╝  ╚═╝"

# render_word PALABRA -> imprime 6 filas en la variable global WORD_ROWS
render_word() {
    local word="$1" r i ch parts
    WORD_ROWS=("" "" "" "" "" "")
    for ((i=0; i<${#word}; i++)); do
        ch="${word:i:1}"
        IFS='|' read -r -a parts <<< "${GLYPH[$ch]}"
        for r in 0 1 2 3 4 5; do WORD_ROWS[r]+="${parts[r]} "; done
    done
}

# colorea: relleno █ brillante, extrusión (╗║╝╚═╔) en sombra => efecto 3D
# $1=fila  $2=color relleno (256)  $3=color sombra (256)
shade_row() {
    printf '%s' "$1" | sed -e "s/█\+/\x1b[1;38;5;$2m&\x1b[0m/g" \
        -e "s/[╗║╝╚═╔]\+/\x1b[38;5;$3m&\x1b[0m/g"
}

banner_delay() { [ "$BANNER_ANIMATED" = "0" ] && sleep "$1" 2>/dev/null; return 0; }

draw_logo() {
    local cols pad row half left right
    cols=$(tput cols 2>/dev/null || echo 60)
    # --- Oso (mitad cian / mitad dorado) ---
    for row in "${BEAR_ART[@]}"; do
        half=$(( ${#row} / 2 ))
        left="${row:0:half}"; right="${row:half}"
        printf '%*s' $(( (cols - ${#row}) / 2 > 0 ? (cols - ${#row}) / 2 : 0 )) ''
        printf '\033[1;38;5;51m%s\033[1;38;5;214m%s\033[0m\n' "$left" "$right"
        banner_delay 0.04
    done
    echo ""
    # --- Título 3D ---
    local rows=() i
    if [ "$cols" -ge 66 ]; then
        render_word HIVE;  local h=("${WORD_ROWS[@]}")
        render_word BEAR;  local b=("${WORD_ROWS[@]}")
        for i in 0 1 2 3 4 5; do
            printf '%*s' 2 ''
            shade_row "${h[i]}" 214 130
            printf ' '
            shade_row "${b[i]}" 51 31
            echo ""
            banner_delay 0.05
        done
    else
        render_word HIVE; for i in 0 1 2 3 4 5; do printf ' '; shade_row "${WORD_ROWS[i]}" 214 130; echo ""; banner_delay 0.05; done
        render_word BEAR; for i in 0 1 2 3 4 5; do printf ' '; shade_row "${WORD_ROWS[i]}" 51 31; echo ""; banner_delay 0.05; done
    fi
    echo -e "${C_CYAN}  ▌ ${C_WHT}Termux${C_YEL}HiveBear ${C_DIM}• $(t 'Inferencia IA P2P descentralizada' 'Decentralized P2P AI inference') • by kuromi04${C_RST}"
}

show_banner() {
    clear
    # Primera vez: animación; pulsa cualquier tecla para saltarla
    if [ "$BANNER_ANIMATED" = "0" ]; then
        if read -r -s -n 1 -t 0.01 _; then BANNER_ANIMATED=1; fi
    fi
    draw_logo
    BANNER_ANIMATED=1
    echo -e "${C_DIM}  HIVE: ${C_GRN}ACTIVE${C_DIM} | NODE: ${C_GRN}ONLINE${C_DIM} | P2P: ${C_CYAN}READY${C_RST}"
    hr
    # Estado rápido
    local srv mesh_ram models
    if pgrep -f "hivebear serve" >/dev/null 2>&1; then
        srv="${C_GRN}●$(t ' API activa' ' API running')${C_RST}"
    else
        srv="${C_DIM}○$(t ' API detenida' ' API stopped')${C_RST}"
    fi
    models=0
    if list_models; then models=${#LOCAL_MODELS[@]}; fi
    mesh_ram=$(awk '/MemAvailable/ {printf "%d", $2/1024}' /proc/meminfo 2>/dev/null)
    echo -e " $srv  ${C_DIM}|${C_RST} 📦 $models $(t 'modelos' 'models')  ${C_DIM}|${C_RST} 🧠 ${mesh_ram:-?} MB $(t 'libres' 'free')"
    hr
}

# ---- Acciones --------------------------------------------------------------
action_chat() {
    need_hivebear || { pause; return; }
    if pick_model; then
        RUST_LOG=error hivebear run "$SELECTED_PATH"
    else
        err "Selección cancelada o inválida." "Selection cancelled or invalid."
        pause
    fi
}

action_serve() {
    need_hivebear || { pause; return; }
    say "🌐 Iniciando API en http://localhost:11434 (Ctrl+C para detener)..." "🌐 Starting API on http://localhost:11434 (Ctrl+C to stop)..."
    RUST_LOG=error hivebear serve
    pause
}

action_stop() {
    local pids
    pids=$(pgrep -f "hivebear serve")
    if [ -n "$pids" ]; then
        # shellcheck disable=SC2086
        kill $pids 2>/dev/null || kill -9 $pids 2>/dev/null
        ok "Servidor API detenido." "API server stopped."
    else
        info "No hay ningún servidor API ejecutándose." "No API server is running."
    fi
    pause
}

action_hardware() {
    local total free
    total=$(awk '/MemTotal/ {printf "%d", $2/1024}' /proc/meminfo)
    free=$(awk '/MemAvailable/ {printf "%d", $2/1024}' /proc/meminfo)
    [ -z "$free" ] && free=$(awk '/MemFree/ {printf "%d", $2/1024}' /proc/meminfo)
    hr
    echo -e " 🧠 RAM: ${C_WHT}${total} MB${C_RST} $(t 'total' 'total') | ${C_GRN}${free} MB${C_RST} $(t 'disponibles' 'available')"
    hr
    say "🟢 Pequeños (< 2GB): Qwen 2.5 0.5B (~398MB), TinyLlama 1.1B (~637MB), Gemma 2B (~1.5GB)" \
        "🟢 Small (< 2GB): Qwen 2.5 0.5B (~398MB), TinyLlama 1.1B (~637MB), Gemma 2B (~1.5GB)"
    if [ "$free" -gt 3000 ]; then
        say "🔥 Medianos (recomendados): Llama 3 8B (~4.7GB), Mistral 7B (~4.1GB), Qwen 2.5 7B (~4.2GB)" \
            "🔥 Medium (recommended): Llama 3 8B (~4.7GB), Mistral 7B (~4.1GB), Qwen 2.5 7B (~4.2GB)"
    else
        info "Sin RAM suficiente para 7B-8B (~4GB libres)." "Not enough RAM for 7B-8B (~4GB free)."
    fi
    if [ "$free" -gt 8000 ]; then
        say "🚀 Grandes: Qwen 2.5 14B (~8.5GB), Mixtral 8x7B (~26GB)" "🚀 Large: Qwen 2.5 14B (~8.5GB), Mixtral 8x7B (~26GB)"
    fi
    echo ""
    say "💡 Búscalos en «Modelos → Buscar en HuggingFace»." "💡 Find them in «Models → Search HuggingFace»."
    pause
}

action_storage() {
    hr
    if [ -d "$MODELS_DIR" ]; then
        echo -e " 💾 $(t 'Almacenamiento total' 'Total storage'): ${C_WHT}$(du -sh "$MODELS_DIR" | cut -f1)${C_RST}"
        echo ""
        if list_models; then print_models; else info "Sin modelos." "No models."; fi
    else
        echo " 💾 0 B"
    fi
    hr
    pause
}

action_download_default() {
    download_default && ok "Modelo verificado/descargado." "Model verified/downloaded."
    pause
}

action_search_hf() {
    local term
    say "🔍 Buscador HuggingFace (vacío = volver)" "🔍 HuggingFace search (blank = back)"
    ask "Término (ej. DeepSeek, Mistral): " "Search term (e.g. DeepSeek, Mistral): " term
    [ -z "$term" ] && return
    if ! command -v jq >/dev/null 2>&1; then
        info "Instalando jq..." "Installing jq..."
        pkg install -y jq || { err "No se pudo instalar jq." "Could not install jq."; pause; return; }
    fi
    say "⏳ Buscando..." "⏳ Searching..."
    local ids
    ids=$(curl -fsS "https://huggingface.co/api/models?search=${term}+gguf&sort=downloads&direction=-1&limit=8" | jq -r '.[].modelId')
    if [ -z "$ids" ]; then err "Sin resultados." "No results."; pause; return; fi
    local repos i
    mapfile -t repos <<< "$ids"
    for i in "${!repos[@]}"; do printf "  ${C_CYAN}%2d)${C_RST} %s\n" "$((i+1))" "${repos[$i]}"; done
    echo -e "  ${C_CYAN} 0)${C_RST} $(t 'Cancelar' 'Cancel')"
    local ri
    ask "Repositorio: " "Repository: " ri
    if ! [[ "$ri" =~ ^[0-9]+$ ]] || [ "$ri" -lt 1 ] || [ "$ri" -gt "${#repos[@]}" ]; then return; fi
    local repo="${repos[$((ri-1))]}"
    say "⏳ Buscando archivos GGUF en $repo..." "⏳ Looking for GGUF files in $repo..."
    local files
    files=$(curl -fsS "https://huggingface.co/api/models/${repo}/tree/main" | jq -r '.[] | select(.type=="file" and (.path|endswith(".gguf"))) | "\(.path)|\(.size)"')
    if [ -z "$files" ]; then err "Sin archivos .gguf." "No .gguf files."; pause; return; fi
    local fl names=() line name bytes human
    mapfile -t fl <<< "$files"
    for i in "${!fl[@]}"; do
        name="${fl[$i]%%|*}"; bytes="${fl[$i]##*|}"
        names+=("$name")
        human=$(numfmt --to=iec --suffix=B "$bytes" 2>/dev/null || echo "${bytes} B")
        printf "  ${C_CYAN}%2d)${C_RST} %s ${C_DIM}(%s)${C_RST}\n" "$((i+1))" "$name" "$human"
    done
    echo -e "  ${C_CYAN} 0)${C_RST} $(t 'Cancelar' 'Cancel')"
    local fi_
    ask "Archivo a descargar: " "File to download: " fi_
    if ! [[ "$fi_" =~ ^[0-9]+$ ]] || [ "$fi_" -lt 1 ] || [ "$fi_" -gt "${#names[@]}" ]; then return; fi
    local sel="${names[$((fi_-1))]}"
    mkdir -p "$MODELS_DIR"
    say "📥 Descargando $sel..." "📥 Downloading $sel..."
    if curl -L -C - -o "$MODELS_DIR/$sel" "https://huggingface.co/${repo}/resolve/main/${sel}"; then
        ok "Descarga completada." "Download complete."
    else
        err "Falló la descarga." "Download failed."
    fi
    pause
}

action_delete_model() {
    if ! list_models; then info "No hay modelos descargados." "No models downloaded."; pause; return; fi
    say "🗑️ Modelos en $MODELS_DIR:" "🗑️ Models in $MODELS_DIR:"
    print_models
    echo -e "  ${C_CYAN} 0)${C_RST} $(t 'Volver' 'Back')"
    local idx confirm
    ask "Número a BORRAR: " "Number to DELETE: " idx
    if [[ "$idx" =~ ^[0-9]+$ ]] && [ "$idx" -ge 1 ] && [ "$idx" -le "${#LOCAL_MODELS[@]}" ]; then
        local f="${LOCAL_MODELS[$((idx-1))]}"
        ask "⚠️ ¿Borrar $f? (s/n): " "⚠️ Delete $f? (y/n): " confirm
        if [[ "$confirm" == [sSyY]* ]]; then
            rm -f "$MODELS_DIR/$f" && ok "Modelo borrado." "Model deleted."
        else
            info "Cancelado." "Cancelled."
        fi
        pause
    fi
}

action_update() {
    say "🔄 Buscando actualizaciones..." "🔄 Checking for updates..."
    local parent
    parent="$(dirname "$(realpath "$0" 2>/dev/null || echo "$0")")"
    if [ -d "$parent/.git" ]; then
        (cd "$parent" && { git pull --ff-only || git pull --rebase --autostash; } && bash install.sh)
    else
        curl -fsSL https://raw.githubusercontent.com/kuromi04/TermuxHiveBear/refs/heads/main/install.sh | bash
    fi
    pause
}

toggle_lang() {
    if [ "$LANG_MODE" = "ES" ]; then LANG_MODE="EN"; else LANG_MODE="ES"; fi
    save_state
}

# ---- Mesh ------------------------------------------------------------------
fix_mesh_config() {
    local cfg="$STATE_DIR/config.toml"
    if [ ! -f "$cfg" ]; then
        hivebear config reset >/dev/null 2>&1
    elif grep -Eq "34\.66\.188\.245|http://34\.63\.209\.220" "$cfg" 2>/dev/null; then
        sed -i -e 's|http://34\.66\.188\.245|https://34-63-209-220.sslip.io|g' \
               -e 's|http://34\.63\.209\.220|https://34-63-209-220.sslip.io|g' \
               -e 's|34\.66\.188\.245|34-63-209-220.sslip.io|g' "$cfg" 2>/dev/null
    fi
}

normalize_addr() { # $1 -> host:puerto
    case "$1" in
        *:*) echo "$1" ;;
        *)   echo "$1:$MESH_PORT" ;;
    esac
}

mesh_chat_lan() {
    local default="${PC_ADDR:-192.168.0.4:$MESH_PORT}" input
    ask "IP de tu PC [Enter = $default]: " "Your PC IP [Enter = $default]: " input
    PC_ADDR="$(normalize_addr "${input:-$default}")"
    save_state
    echo -e "${C_CYAN}🔗 $(t 'Conectando a' 'Connecting to') $PC_ADDR (QUIC)...${C_RST}"
    RUST_LOG=error hivebear mesh run "remote_model" --peer "$PC_ADDR"
    pause
}

mesh_menu() {
    need_hivebear || { pause; return; }
    fix_mesh_config
    while true; do
        show_banner
        echo -e " ${C_WHT}🕸️  $(t 'Red Mesh P2P' 'P2P Mesh Network')${C_RST}"
        [ -n "$PC_ADDR" ] && echo -e " ${C_DIM}$(t 'Última PC' 'Last PC'): $PC_ADDR${C_RST}"
        echo ""
        echo -e " ${C_CYAN}1)${C_RST} 💬 $(t 'Chatear con tu PC (WiFi LAN, IP directa)' 'Chat with your PC (WiFi LAN, direct IP)')"
        echo -e " ${C_CYAN}2)${C_RST} 🔍 $(t 'Chatear con auto-detección P2P (UDP 7877)' 'Chat with P2P auto-discovery (UDP 7877)')"
        echo -e " ${C_CYAN}3)${C_RST} 🤝 $(t 'Prestar CPU a la red (contribute)' 'Share CPU with the network (contribute)')"
        echo -e " ${C_CYAN}4)${C_RST} 📡 $(t 'Estado de la red' 'Network status')"
        echo -e " ${C_CYAN}5)${C_RST} 🔗 $(t 'Compartir modelo vía web (share)' 'Share model via web link (share)')"
        echo -e " ${C_CYAN}6)${C_RST} ⚖️  $(t 'Ranking Karma en vivo' 'Live Karma ranking')"
        echo -e " ${C_CYAN}0)${C_RST} ↩️  $(t 'Volver' 'Back')"
        hr
        local c
        ask "Opción: " "Option: " c
        case "$c" in
            1) mesh_chat_lan ;;
            2)
                echo -e "${C_CYAN}🔍 $(t 'Buscando nodos en tu WiFi...' 'Discovering nodes on local WiFi...')${C_RST}"
                RUST_LOG=error hivebear mesh run "remote_model"
                pause ;;
            3)
                local first=""
                list_models && first="$(printf '%s\n' "${LOCAL_MODELS[@]}" | grep -m1 -i '\.gguf$')"
                if [ -n "$first" ]; then
                    hivebear contribute --port 7882 --model "$MODELS_DIR/$first"
                else
                    hivebear contribute --port 7882
                fi
                pause ;;
            4) hivebear mesh status; pause ;;
            5) hivebear share; pause ;;
            6)
                local dash_json
                if dash_json=$(curl -fsSL "$COORDINATOR_URL/dashboard" 2>/dev/null); then
                    if command -v jq >/dev/null 2>&1; then
                        echo ""
                        echo -e " ${C_BOLD}${C_CYAN}⚖️  Ranking Karma en Vivo${C_RST}"
                        echo -e " $(echo "$dash_json" | jq -r '"Activos: \(.total_active_nodes) | Dispositivos: \(.total_known_devices) | Karma total: +\(.total_karma_circulating) | Tokens: \(.total_tokens_served)"')"
                        echo -e " ${C_DIM}──────────────────────────────────────────────────────────${C_RST}"
                        echo "$dash_json" | jq -r '
                            (.devices // [])
                            | sort_by(-.karma, -.tokens_served)
                            | .[:10][]
                            | " \(if .online then "● ON " else "○ OFF" end) | +\(.karma) pts [\(.karma_tier)] | \(.tokens_served) tok | \(.device_name)"
                        '
                    else
                        echo "$dash_json"
                    fi
                else
                    err "No se pudo consultar el coordinador." "Could not reach the coordinator."
                fi
                pause ;;
            0|"") return ;;
            *) err "Opción inválida." "Invalid option."; sleep 1 ;;
        esac
    done
}

# ---- Submenús --------------------------------------------------------------
models_menu() {
    while true; do
        show_banner
        echo -e " ${C_WHT}📦 $(t 'Modelos' 'Models')${C_RST}"
        echo ""
        echo -e " ${C_CYAN}1)${C_RST} 🔍 $(t 'Buscar y descargar (HuggingFace)' 'Search and download (HuggingFace)')"
        echo -e " ${C_CYAN}2)${C_RST} 📥 $(t 'Descargar / verificar Qwen 2.5 0.5B' 'Download / verify Qwen 2.5 0.5B')"
        echo -e " ${C_CYAN}3)${C_RST} 🗑️  $(t 'Gestionar / borrar modelos' 'Manage / delete models')"
        echo -e " ${C_CYAN}4)${C_RST} 💾 $(t 'Almacenamiento usado' 'Storage used')"
        echo -e " ${C_CYAN}0)${C_RST} ↩️  $(t 'Volver' 'Back')"
        hr
        local c
        ask "Opción: " "Option: " c
        case "$c" in
            1) action_search_hf ;;
            2) action_download_default ;;
            3) action_delete_model ;;
            4) action_storage ;;
            0|"") return ;;
            *) err "Opción inválida." "Invalid option."; sleep 1 ;;
        esac
    done
}

system_menu() {
    while true; do
        show_banner
        echo -e " ${C_WHT}⚙️  $(t 'Sistema' 'System')${C_RST}"
        echo ""
        echo -e " ${C_CYAN}1)${C_RST} 📊 $(t 'Hardware y recomendaciones' 'Hardware and recommendations')"
        echo -e " ${C_CYAN}2)${C_RST} ❓ $(t 'Ayuda de HiveBear' 'HiveBear help')"
        echo -e " ${C_CYAN}3)${C_RST} 🔄 $(t 'Actualizar TermuxHiveBear' 'Update TermuxHiveBear')"
        echo -e " ${C_CYAN}4)${C_RST} 🌐 $(t 'Cambiar idioma / Switch to English' 'Switch language / Cambiar a Español')"
        echo -e " ${C_CYAN}0)${C_RST} ↩️  $(t 'Volver' 'Back')"
        hr
        local c
        ask "Opción: " "Option: " c
        case "$c" in
            1) action_hardware ;;
            2) hivebear --help; pause ;;
            3) action_update ;;
            4) toggle_lang ;;
            0|"") return ;;
            *) err "Opción inválida." "Invalid option."; sleep 1 ;;
        esac
    done
}

# ---- Menú principal --------------------------------------------------------
main_menu() {
    while true; do
        show_banner
        echo -e " ${C_CYAN}1)${C_RST} 💬 $(t 'Chat interactivo (elegir modelo)' 'Interactive chat (pick a model)')"
        echo -e " ${C_CYAN}2)${C_RST} 🕸️  $(t 'Red Mesh P2P (chatear con tu PC / compartir CPU)' 'P2P Mesh (chat with your PC / share CPU)')"
        echo -e " ${C_CYAN}3)${C_RST} 🌐 $(t 'Iniciar servidor API (OpenAI / Ollama)' 'Start API server (OpenAI / Ollama)')"
        echo -e " ${C_CYAN}4)${C_RST} 🛑 $(t 'Detener servidor API' 'Stop API server')"
        echo -e " ${C_CYAN}5)${C_RST} 📦 $(t 'Modelos (buscar, descargar, borrar)' 'Models (search, download, delete)')"
        echo -e " ${C_CYAN}6)${C_RST} ⚙️  $(t 'Sistema (hardware, ayuda, actualizar, idioma)' 'System (hardware, help, update, language)')"
        echo -e " ${C_CYAN}0)${C_RST} ❌ $(t 'Salir' 'Exit')"
        hr
        local c
        ask "Selecciona una opción: " "Select an option: " c
        case "$c" in
            1) action_chat ;;
            2) mesh_menu ;;
            3) action_serve ;;
            4) action_stop ;;
            5) models_menu ;;
            6) system_menu ;;
            0|q|Q)
                echo ""
                jobs -p | xargs -r kill >/dev/null 2>&1 || true
                say "👋 ¡Hasta luego! ✨ Sellado por kuromi04 ✨" "👋 Goodbye! ✨ Sealed by kuromi04 ✨"
                exit 0 ;;
            *) err "Opción no válida." "Invalid option."; sleep 1 ;;
        esac
    done
}

# Ctrl+C detiene solo el comando hijo (chat/serve) y vuelve al menú
trap 'echo' INT
load_state
main_menu
