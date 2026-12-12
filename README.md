<p align="center">
  <img src="termux_hivebear_banner.jpg" alt="TermuxHiveBear Banner" width="100%" />
</p>

<p align="center">
  <img src="assets/logo-readme.png" alt="HiveBear Logo" width="84" />
</p>

<h1 align="center">TermuxHiveBear</h1>

<p align="center">
  <strong>AI in your pocket: run local models or connect your Android terminal to your PC Mesh (WiFi &amp; 4G/5G).</strong><br>
  <em>IA en tu bolsillo: ejecuta modelos locales o conecta tu terminal Android al Mesh de tu PC (WiFi y 4G/5G).</em>
</p>

<p align="center">
  <a href="https://github.com/kuromi04/HiveBear"><img src="https://img.shields.io/badge/Core-kuromi04%2FHiveBear-f59e0b?style=for-the-badge&logo=github" alt="Core Repo" /></a>
  <a href="https://github.com/termux/termux-app/releases"><img src="https://img.shields.io/badge/Termux-Official%20GitHub-10b981?style=for-the-badge&logo=android" alt="Termux Official" /></a>
  <a href="https://github.com/kuromi04/TermuxHiveBear"><img src="https://img.shields.io/badge/Version-v0.2.47-3b82f6?style=for-the-badge" alt="Version v0.2.47" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-zinc?style=for-the-badge" alt="MIT License" /></a>
</p>

<p align="center">
  <a href="#english">🇬🇧 English</a> ·
  <a href="#español">🇪🇸 Español</a> ·
  <a href="https://kuromi04.github.io/HiveBear/">🌐 Official Website</a> ·
  <a href="https://kuromi04.github.io/HiveBear/dashboard.html">📡 Live Network</a>
</p>

---

## ⚡ 1-Line Install / Instalación en 1 Línea

```bash
curl -fsSL https://raw.githubusercontent.com/kuromi04/TermuxHiveBear/main/install.sh | bash
```

Or clone &amp; install / *O clona e instala:*

```bash
git clone https://github.com/kuromi04/TermuxHiveBear.git && cd TermuxHiveBear && bash install.sh
```

After installing, run from anywhere / *Tras instalar, ejecuta desde cualquier carpeta:*

```bash
termuxhivebear
```

---

<a name="english"></a>
## 🇬🇧 English Documentation

### 📌 What is TermuxHiveBear?
**TermuxHiveBear** is the official Android **Termux** edition of [HiveBear](https://github.com/kuromi04/HiveBear). It gives you an interactive bilingual terminal menu (`termuxhivebear`) and the native ARM64 `hivebear` binary so you can:
- **Chat 100% offline** with lightweight `.gguf` models directly on your phone.
- **Connect to your PC via P2P Mesh** (`hivebear mesh run`) over local WiFi or 4G/5G mobile data — using your PC's CPU/GPU without heating up your phone or filling its storage.
- **Attach files &amp; code** directly in chat using `/attach <file>`.
- **Earn &amp; spend Karma** with Ed25519-signed `WorkReceipt`s (0 Karma cost on local WiFi LAN).

### 📲 Important Termux Requirement
> ⚠️ **Always install Termux from GitHub Releases** ([termux/termux-app/releases](https://github.com/termux/termux-app/releases)). Do **not** use the legacy Play Store version, as its package repositories are deprecated.

### ✨ What's New in `v0.2.47`
- **Single-Prompt Mesh Chat Fix:** `hivebear mesh run` now filters responses strictly by `session_id` and handles PC model-loading keepalives cleanly — your very first question answers immediately without needing to send it twice.
- **`/attach <file>` Support:** Attach text/code/documents right from Termux in both local and Mesh chats.
- **Global 4G/5G HTTPS Relay:** Automatic fallback to the Ed25519-authenticated HTTPS coordinator (`https://34-63-209-220.sslip.io`) when mobile carrier NAT blocks direct UDP.
- **Automatic Node Failover &amp; Karma Spec:** Backed by `(token, layer)` checkpoints, atomic Karma claims, and [`KARMA_SPEC.md`](docs/KARMA_SPEC.md).

### 🎛️ Interactive Menu (`termuxhivebear`)
1. **💬 Start Interactive Chat** — Offline terminal chat with any downloaded `.gguf` model.
2. **🌐 Start / Stop Local API Server** — Local OpenAI/Ollama-compatible endpoint (`http://localhost:11434`).
3. **📊 Hardware Recommendations** — Detects your phone's RAM/CPU and suggests models that fit smoothly.
4. **📦 Quick Model Download &amp; Search** — One-click `Qwen 2.5 0.5B` or search HuggingFace directly.
5. **🕸️ P2P Mesh Network** — Connect to your PC by LAN IP (`192.168.0.x:7878`), UDP auto-discovery, or check `hivebear mesh status`.
6. **🌐 Bilingual Toggle** — Switch the menu between English and Spanish anytime.

---

<a name="español"></a>
## 🇪🇸 Documentación en Español

### 📌 ¿Qué es TermuxHiveBear?
**TermuxHiveBear** es la edición oficial para **Termux (Android)** de [HiveBear](https://github.com/kuromi04/HiveBear). Incluye un menú interactivo bilingüe (`termuxhivebear`) y el binario nativo ARM64 `hivebear` para que puedas:
- **Chatear 100% offline** con modelos `.gguf` ligeros directamente en tu teléfono.
- **Conectarte al Mesh de tu PC** (`hivebear mesh run`) por WiFi local o datos móviles 4G/5G, usando la potencia de tu computadora sin calentar el celular ni llenar su memoria.
- **Adjuntar archivos y código** en el chat usando `/attach <archivo>`.
- **Ganar y usar Karma** con recibos criptográficos Ed25519 (y **0 Karma de costo** en tu WiFi local).

### 📲 Requisito Importante de Termux
> ⚠️ **Instala siempre Termux desde GitHub Releases** ([termux/termux-app/releases](https://github.com/termux/termux-app/releases)). **No** uses la versión antigua de Play Store porque sus repositorios están descontinuados.

### ✨ Novedades en `v0.2.47`
- **Chat Mesh corregido a la primera:** `hivebear mesh run` ahora filtra por `session_id` e ignora los *keepalives* de carga de modelo en PC, respondiendo siempre a tu primera pregunta sin tener que escribirla dos veces.
- **Soporte `/attach <archivo>`:** Adjunta archivos de texto o código desde Termux tanto en chat local como en Mesh.
- **Conectividad Global 4G/5G:** Respaldo automático por HTTPS Relay autenticado con Ed25519 (`https://34-63-209-220.sslip.io`) cuando tu operadora móvil bloquea UDP directo.
- **Recuperación automática y Karma atómico:** Respaldado por checkpoints `(token, capa)` y la especificación [`KARMA_SPEC.md`](docs/KARMA_SPEC.md).

### 🎛️ Opciones del Menú (`termuxhivebear`)
1. **💬 Iniciar Chat Interactivo** — Chat offline en terminal con cualquier modelo `.gguf` descargado.
2. **🌐 Iniciar / Detener Servidor API** — Servidor local compatible con OpenAI/Ollama (`http://localhost:11434`).
3. **📊 Ver Recomendaciones de Hardware** — Analiza la RAM y CPU de tu Android para recomendar modelos fluidos.
4. **📦 Descarga Rápida y Búsqueda** — Descarga `Qwen 2.5 0.5B` en un clic o busca modelos en HuggingFace.
5. **🕸️ Red Mesh P2P** — Conéctate a tu PC por IP local (`192.168.0.x:7878`), auto-detección UDP o revisa `hivebear mesh status`.
6. **🌐 Cambiar Idioma** — Alterna todo el menú entre Español e Inglés al instante.

---

<p align="center">
  Maintained by <a href="https://github.com/kuromi04">@kuromi04</a> · <a href="https://github.com/kuromi04/HiveBear">HiveBear Desktop &amp; APK</a> · MIT License
</p>
