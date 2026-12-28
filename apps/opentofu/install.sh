#!/usr/bin/env bash
set -euo pipefail

install_brew() {
  require_brew opentofu
}

install_pacman() {
  require_pacman opentofu
}

# Debian and Ubuntu do not ship OpenTofu; it comes from the project's own repo.
install_apt() {
  local list="/etc/apt/sources.list.d/opentofu.list"
  local release_key="/etc/apt/keyrings/opentofu.gpg"
  local repo_key="/etc/apt/keyrings/opentofu-repo.gpg"

  if [[ ! -f "$list" ]]; then
    info "Adding OpenTofu apt repository"
    sudo install -m 0755 -d /etc/apt/keyrings
    pkg_record root_path "$release_key"
    curl -fsSL https://get.opentofu.org/opentofu.gpg \
      | sudo tee "$release_key" > /dev/null
    pkg_record root_path "$repo_key"
    curl -fsSL https://packages.opentofu.org/opentofu/tofu/gpgkey \
      | sudo gpg --batch --yes --dearmor -o "$repo_key"
    sudo chmod a+r "$release_key" "$repo_key"

    # Written last: its presence marks the repository setup as complete
    pkg_record root_path "$list"
    echo "deb [signed-by=$release_key,$repo_key] https://packages.opentofu.org/opentofu/tofu/any/ any main" \
      | sudo tee "$list" > /dev/null
    sudo chmod a+r "$list"
    sudo apt-get update -y
  fi
  require_apt tofu
}
