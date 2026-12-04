# This script is meant to be sourced by sdata/subcmd-install/1.deps-router.sh
# Native NixOS (26.11+ minimal / no-desktop) dependency & system module setup.

NIXOS_CONF="/etc/nixos/configuration.nix"
RAVEN_MODULE_SRC="${REPO_ROOT}/sdata/dist-nixos/raven-dots.nix"
RAVEN_MODULE_DST="/etc/nixos/raven-dots.nix"
RAVEN_USER_DST="/etc/nixos/raven-dots-user.nix"

if [[ ! -f "${NIXOS_CONF}" ]]; then
  printf "${STY_RED}[$0]: ${NIXOS_CONF} not found. Cannot configure NixOS declaratively.${STY_RST}\n"
  exit 1
fi

printf "${STY_CYAN}[$0]: Configuring NixOS module (${RAVEN_MODULE_DST}) for user '$(whoami)'...${STY_RST}\n"
x sudo cp -f "${RAVEN_MODULE_SRC}" "${RAVEN_MODULE_DST}"
x bash -c "printf '\"%s\"\n' \"\$(whoami)\" | sudo tee '${RAVEN_USER_DST}' >/dev/null"

if [[ -f "${NIXOS_CONF}.raven-bak" ]] && grep -qF 'Command "sudo awk' "${NIXOS_CONF}"; then
  printf "${STY_YELLOW}[$0]: Restoring ${NIXOS_CONF} from ${NIXOS_CONF}.raven-bak...${STY_RST}\n"
  x sudo cp -f "${NIXOS_CONF}.raven-bak" "${NIXOS_CONF}"
fi

if ! grep -qF "./raven-dots.nix" "${NIXOS_CONF}"; then
  printf "${STY_YELLOW}[$0]: Backing up ${NIXOS_CONF} to ${NIXOS_CONF}.raven-bak and importing ./raven-dots.nix...${STY_RST}\n"
  x sudo cp -f "${NIXOS_CONF}" "${NIXOS_CONF}.raven-bak"
  x sudo bash -c "awk '!done && /imports[[:space:]]*=[[:space:]]*\\[/ { sub(/imports[[:space:]]*=[[:space:]]*\\[/, \"&\\n      ./raven-dots.nix\"); done=1 } { print }' '${NIXOS_CONF}.raven-bak' > '${NIXOS_CONF}'"
  if ! grep -qF "./raven-dots.nix" "${NIXOS_CONF}"; then
    printf "${STY_RED}[$0]: Could not find 'imports = [' in ${NIXOS_CONF}. Add ./raven-dots.nix manually.${STY_RST}\n"
    exit 1
  fi
fi

printf "${STY_CYAN}[$0]: Rebuilding NixOS system configuration (nixos-rebuild switch)...${STY_RST}\n"
x sudo nixos-rebuild switch
