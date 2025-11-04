#!/usr/bin/env zsh
# ==============================================================================
# Intel GPU Optimization Script for Fedora
# Author: João Gabriel Furlan
# Description: Optimize Fedora for Intel UHD Graphics (i915)
# ==============================================================================

set -e  # Exit on any error

echo "🧠 Iniciando otimizações para GPU Intel (i915)..."

# --- 1️⃣ Atualização do sistema ---
echo "🔄 Atualizando sistema..."
sudo dnf upgrade --refresh -y --exclude=kernel*

# --- 2️⃣ Instalação de drivers e utilitários Intel ---
echo "💻 Instalando drivers Intel e utilitários VAAPI..."
sudo dnf install -y intel-media-driver libva-intel-driver libva-utils mesa-demos powertop

# --- 3️⃣ Criação de configuração X11 para TearFree + TripleBuffer ---
echo "🧩 Configurando X11 para melhor desempenho gráfico..."
sudo mkdir -p /etc/X11/xorg.conf.d
sudo tee /etc/X11/xorg.conf.d/20-intel.conf > /dev/null <<'EOF'
Section "Device"
    Identifier  "Intel Graphics"
    Driver      "intel"
    Option      "TearFree" "true"
    Option      "AccelMethod" "sna"
    Option      "TripleBuffer" "true"
EndSection
EOF

# --- 4️⃣ Bloqueio de drivers indesejados (NVIDIA/Nouveau) ---
echo "🚫 Bloqueando drivers NVIDIA/Nouveau..."
sudo tee /etc/modprobe.d/blacklist-nouveau.conf > /dev/null <<'EOF'
blacklist nouveau
blacklist nova_core
options nouveau modeset=0
EOF

sudo dracut --force

# --- 5️⃣ Habilitar otimização de energia ---
echo "🔋 Ativando otimizações de energia Intel..."
sudo systemctl enable powertop.service || true
sudo powertop --auto-tune

# --- 6️⃣ Testes e informações ---
echo "🔍 Verificando driver em uso..."
lspci -k | grep -A 2 -E "(VGA|3D)"

echo "🎞️ Verificando aceleração VAAPI..."
vainfo | grep -E "Driver|Codec" || echo "⚠️ AVISO: vainfo não retornou codecs, verifique se está em sessão gráfica ativa."

echo "⚙️ Testando renderização OpenGL..."
glxinfo | grep "OpenGL renderer" || echo "ℹ️ glxinfo requer sessão X11 ativa."

# --- 7️⃣ Limpeza final ---
echo "🧹 Limpando pacotes antigos..."
sudo dnf autoremove -y
sudo dnf clean all -y

echo "✅ Otimizações concluídas, senhor!"
echo "👉 Recomenda-se reiniciar o sistema agora: sudo reboot"

