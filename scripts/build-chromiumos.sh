#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BOARD="infinix-x6882"
OVERLAY="overlay-${BOARD}"
WORKSPACE="${CHROMIUMOS_WORKSPACE:-${HOME}/chromiumos-x6882}"
JOBS="${REPO_JOBS:-8}"
MODE="${1:-sync}"

fail() { echo "ERRO: $*" >&2; exit 1; }
need_cmd() { command -v "$1" >/dev/null 2>&1 || fail "Comando ausente: $1"; }

case "$MODE" in
  sync|packages|image) ;;
  *) fail "Uso: bash $0 {sync|packages|image}" ;;
esac

need_cmd repo
need_cmd git
need_cmd python3

if [[ "$MODE" == "image" ]]; then
  KERNEL_SRC="${X6882_KERNEL_SOURCE:-}"
  KERNEL_DEFCONFIG="${X6882_KERNEL_DEFCONFIG:-}"
  [[ -n "$KERNEL_SRC" && -d "$KERNEL_SRC" ]] || fail "Defina X6882_KERNEL_SOURCE para a árvore COMPLETA do kernel X6882. O repositório público atualmente inspecionado contém apenas Image.gz/DTB/módulos/headers."
  [[ -f "$KERNEL_SRC/Makefile" && -d "$KERNEL_SRC/arch/arm64" && -d "$KERNEL_SRC/drivers" ]] || fail "X6882_KERNEL_SOURCE não parece conter o código-fonte Linux completo (Makefile, arch/arm64 e drivers são obrigatórios)."
  [[ -n "$KERNEL_DEFCONFIG" && -f "$KERNEL_DEFCONFIG" ]] || fail "Defina X6882_KERNEL_DEFCONFIG para o defconfig correspondente ao kernel e firmware do X6882."
  [[ -f "$ROOT/boards/infinix-x6882/kernel/PORT_READY" ]] || fail "A integração kernel/BSP/boot do X6882 ainda não foi validada. Veja boards/infinix-x6882/KERNEL_PORT_STATUS.md. Não será publicada uma imagem genérica como se fosse instalável no telefone."
fi

mkdir -p "$WORKSPACE"
cd "$WORKSPACE"
if [[ ! -d ".repo" ]]; then
  repo init -u https://chromium.googlesource.com/chromiumos/manifest -b main
fi

repo sync -j"$JOBS"
mkdir -p "src/overlays/$OVERLAY"
cp -a "$ROOT/boards/infinix-x6882/overlay/." "src/overlays/$OVERLAY/"

cros_sdk -- setup_board --board="$BOARD"

if [[ "$MODE" == "sync" ]]; then
  echo "Fontes ChromiumOS sincronizadas e overlay $OVERLAY instalado."
  echo "Próxima etapa: bash $ROOT/scripts/build-chromiumos.sh packages"
  exit 0
fi

cros_sdk -- ./build_packages --board="$BOARD"

if [[ "$MODE" == "packages" ]]; then
  echo "Pacotes ChromiumOS compilados. Isto ainda não é uma imagem inicializável para o telefone."
  exit 0
fi

# A real kernel ebuild, board patches, boot image layout and recovery flow must
# be completed and hardware-tested before PORT_READY is created.
fail "Integração de kernel/BSP/boot não concluída. Não grave uma imagem genérica no X6882."
