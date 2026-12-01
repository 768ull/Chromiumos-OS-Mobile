# Mapa dos componentes upstream

| Recurso | Fonte original |
|---|---|
| Ash shell, shelf, status area, launcher, window manager, touch | `chromium/src/ash/` |
| Settings | `chrome/browser/resources/settings/`, `chrome/browser/ui/webui/settings/` |
| Files | `ui/file_manager/`, `ash/webui/file_manager/`, `chrome/browser/ash/file_manager/` |
| Terminal/hterm | `chromiumos/apps/libapps` (`terminal/`, `hterm/`) |
| Crosh | `platform2/crosh/` |
| Daemons | `platform2/` (`power_manager/`, `shill/`, `cros-disks/`, `vm_tools/`) |
| Crostini | crosvm, Termina, Concierge, Cicerone, Tremplin, Garcon |

Referências:
- https://chromium.googlesource.com/chromium/src/+/HEAD/ash/README.md
- https://chromium.googlesource.com/chromium/src/+/HEAD/docs/chromeos_build_instructions.md
- https://chromium.googlesource.com/chromium/src/+/HEAD/ui/file_manager/README.md
- https://chromium.googlesource.com/apps/libapps/+/HEAD/terminal/
- https://chromium.googlesource.com/chromiumos/platform2/+/HEAD/README.md
- https://chromium.googlesource.com/chromiumos/docs/+/HEAD/containers_and_vms.md

Ash, Settings, Files e Terminal dependem de serviços ChromeOS, D-Bus, APIs privadas e daemons. O porte precisa executar o daemon, adaptar para API Android páblica ou marcar a função indisponível. Não simular sucesso.
