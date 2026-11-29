#!/usr/bin/env bash
# ==============================================================================
# TermuxHiveBear Automated Installer & Setup Script (v0.2.42)
# Maintained by @kuromi04
# ==============================================================================
set -e

echo "🐻 Instalando y configurando TermuxHiveBear (v0.2.42)..."

# 1. Instalar dependencias
pkg update -y && pkg install curl git -y

# 2. Asegurar repositorio local (funciona incluso al ejecutar con `curl ... | bash`)
SCRIPT_SRC="${BASH_SOURCE[0]:-}"
if [ -n "$SCRIPT_SRC" ] && [ -f "$(dirname "$SCRIPT_SRC")/menu.sh" ]; then
    REPO_DIR="$( cd "$( dirname "$SCRIPT_SRC" )" && pwd )"
else
    REPO_DIR="$HOME/.local/share/termuxhivebear"
    if [ -d "$REPO_DIR/.git" ]; then
        echo "🔄 Actualizando repositorio local en $REPO_DIR..."
        git -C "$REPO_DIR" pull --ff-only || true
    else
        echo "📥 Clonando menú interactivo de TermuxHiveBear..."
        rm -rf "$REPO_DIR"
        if ! git clone --depth 1 https://github.com/kuromi04/TermuxHiveBear.git "$REPO_DIR"; then
            mkdir -p "$REPO_DIR"
            curl -fsSL https://raw.githubusercontent.com/kuromi04/TermuxHiveBear/main/menu.sh -o "$REPO_DIR/menu.sh"
        fi
    fi
fi
chmod +x "$REPO_DIR/menu.sh" 2>/dev/null || true

# 3. Crear directorio de modelos y descargar Qwen 2.5 0.5B (GGUF) si no existe
mkdir -p ~/.cache/hivebear/models
MODEL_PATH="$HOME/.cache/hivebear/models/qwen2.5-0.5b-instruct-q4_k_m.gguf"
if [ ! -f "$MODEL_PATH" ]; then
    echo "📥 Descargando modelo ligero Qwen 2.5 0.5B (GGUF ~398MB)..."
    curl -L -C - -o "$MODEL_PATH" \
      https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_k_m.gguf
else
    echo "✅ El modelo Qwen 2.5 0.5B ya está descargado en tu dispositivo."
fi

# 4. Instalar el binario ARM64 de hivebear
echo "⚙️  Instalando binario nativo ARM64 de hivebear..."

PRIMARY_URL="https://github.com/kuromi04/HiveBear/releases/latest/download/hivebear-aarch64-linux-android.tar.gz"
FALLBACK_URL="https://github.com/kuromi04/TermuxHiveBear/releases/latest/download/hivebear-aarch64-linux-android.tar.gz"

INSTALLED=0

if curl --output /dev/null --silent --head --fail -L "$PRIMARY_URL"; then
    echo "📥 Descargando binario precompilado (ARM64) desde kuromi04/HiveBear..."
    if curl -L -f -o "$PREFIX/tmp/hivebear.tar.gz" "$PRIMARY_URL"; then
        tar xzf "$PREFIX/tmp/hivebear.tar.gz" -C "$PREFIX/bin/"
        chmod +x "$PREFIX/bin/hivebear"
        rm -f "$PREFIX/tmp/hivebear.tar.gz"
        INSTALLED=1
        echo "✅ Binario de hivebear instalado y actualizado correctamente."
    fi
fi

if [ "$INSTALLED" -eq 0 ] && curl --output /dev/null --silent --head --fail -L "$FALLBACK_URL"; then
    echo "📥 Descargando binario precompilado (ARM64) desde kuromi04/TermuxHiveBear..."
    if curl -L -f -o "$PREFIX/tmp/hivebear.tar.gz" "$FALLBACK_URL"; then
        tar xzf "$PREFIX/tmp/hivebear.tar.gz" -C "$PREFIX/bin/"
        chmod +x "$PREFIX/bin/hivebear"
        rm -f "$PREFIX/tmp/hivebear.tar.gz"
        INSTALLED=1
        echo "✅ Binario de hivebear instalado correctamente (fallback)."
    fi
fi

if [ "$INSTALLED" -eq 0 ]; then
    if command -v cargo &> /dev/null; then
        echo "🔨 Compilando hivebear desde código fuente con cargo en Termux..."
        export ANDROID_NDK=$PREFIX
        if (cd "$REPO_DIR" && cargo build --release -p hivebear-cli --bin hivebear --no-default-features --features "api,cloud,candle"); then
            cp "$REPO_DIR/target/release/hivebear" "$PREFIX/bin/hivebear"
            chmod +x "$PREFIX/bin/hivebear"
            INSTALLED=1
            echo "✅ Compilado e instalado correctamente con cargo."
        else
            echo "⚠️ Error al compilar hivebear en Termux."
        fi
    else
        echo "❌ No se encontró cargo ni un release precompilado disponible."
    fi
fi

# 5. Migrar coordinador antiguo a HTTPS oficial (https://34-63-209-220.sslip.io)
for cfg in "$HOME/.config/hivebear/config.toml" "$HOME/.hivebear/config.toml"; do
    if [ -f "$cfg" ]; then
        if grep -Eq "34\.66\.188\.245|http://34\.63\.209\.220" "$cfg" 2>/dev/null; then
            sed -i 's|http://34\.66\.188\.245|https://34-63-209-220.sslip.io|g' "$cfg" 2>/dev/null || true
            sed -i 's|http://34\.63\.209\.220|https://34-63-209-220.sslip.io|g' "$cfg" 2>/dev/null || true
            sed -i 's|34\.66\.188\.245|34-63-209-220.sslip.io|g' "$cfg" 2>/dev/null || true
            echo "🔒 Coordinador migrado a HTTPS en $cfg -> https://34-63-209-220.sslip.io"
        fi
    fi
done

# 6. Crear ejecutables globales (termuxhivebear / termuxhiveBear / TermuxHiveBear)
echo "🔗 Configurando comandos globales (termuxhivebear / termuxhiveBear / TermuxHiveBear)..."
BIN_DIR="$HOME/.local/bin"
mkdir -p "$BIN_DIR"

cat << EOF > "$BIN_DIR/termuxhivebear"
#!/usr/bin/env bash
SCRIPT_DIR="$REPO_DIR"
if [ -f "\$SCRIPT_DIR/menu.sh" ]; then
    bash "\$SCRIPT_DIR/menu.sh"
else
    hivebear --help
fi
EOF

chmod +x "$BIN_DIR/termuxhivebear"
ln -sf "$BIN_DIR/termuxhivebear" "$BIN_DIR/termuxhiveBear" 2>/dev/null || cp "$BIN_DIR/termuxhivebear" "$BIN_DIR/termuxhiveBear"
ln -sf "$BIN_DIR/termuxhivebear" "$BIN_DIR/TermuxHiveBear" 2>/dev/null || cp "$BIN_DIR/termuxhivebear" "$BIN_DIR/TermuxHiveBear"

if [ -d "$PREFIX/bin" ]; then
    cp "$BIN_DIR/termuxhivebear" "$PREFIX/bin/termuxhivebear" 2>/dev/null || true
    cp "$BIN_DIR/termuxhivebear" "$PREFIX/bin/termuxhiveBear" 2>/dev/null || true
    cp "$BIN_DIR/termuxhivebear" "$PREFIX/bin/TermuxHiveBear" 2>/dev/null || true
    chmod +x "$PREFIX/bin/termuxhivebear" "$PREFIX/bin/termuxhiveBear" "$PREFIX/bin/TermuxHiveBear" 2>/dev/null || true
fi

echo ""
echo "🎉 ¡Instalación completada con éxito (Coordinador SSL: https://34-63-209-220.sslip.io)!"
echo "--------------------------------------------------------"
echo "¡Abre el menú interactivo escribiendo cualquiera de estos comandos:"
echo "  - termuxhivebear"
echo "  - termuxhiveBear"
echo "  - TermuxHiveBear"
echo "--------------------------------------------------------"
