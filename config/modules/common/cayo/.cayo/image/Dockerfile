# ~/.cayo/image/Dockerfile: my layer on cayo-image-base, for every guest: the shell and the tools
# the dotfiles expect (jq is for the agent's status line), stow to link them, a current nvim, and uv
# with a Python and nvim's language servers (Python, Lua). What installs into the home (nvim's plugins,
# the agent, a project's virtualenv) is installed from inside the guest.
FROM cayo-image-base
USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
      zsh less ripgrep fd-find fzf build-essential stow jq unzip \
    && rm -rf /var/lib/apt/lists/* \
    && usermod -s /bin/zsh cayo \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd      # Debian's name for it

# nvim, a release: Debian stable's package lags behind. Downloaded at build time, outside any
# guest, so no allow-list needs GitHub for it.
ARG NVIM_VERSION=v0.13.0
RUN arch=$(uname -m | sed 's/aarch64/arm64/') \
    && curl -fsSL "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-$arch.tar.gz" \
      | tar -xz -C /usr/local --strip-components=1

# The tree-sitter CLI, which nvim's config needs to compile its parsers (Debian packages only the
# library). A release binary, like nvim's.
ARG TREE_SITTER_VERSION=v0.27.1
RUN arch=$(uname -m | sed 's/aarch64/arm64/; s/x86_64/x64/') \
    && curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/$TREE_SITTER_VERSION/tree-sitter-linux-$arch.gz" \
      | gunzip > /usr/local/bin/tree-sitter && chmod 755 /usr/local/bin/tree-sitter

# uv, and through it a Python, for the Python projects. Release binaries like nvim's. The
# interpreter is stored outside the home, so it comes from the image and updates with it (the
# minor version is pinned; a rebuild brings its latest patch). UV_PYTHON_INSTALL_DIR stays set in
# guests: it is where uv looks for it. Virtualenvs and packages belong to each guest's home.
ARG UV_VERSION=0.13.15
ARG PYTHON_VERSION=3.14
ENV UV_PYTHON_INSTALL_DIR=/opt/uv/python
RUN curl -fsSL "https://github.com/astral-sh/uv/releases/download/$UV_VERSION/uv-$(uname -m)-unknown-linux-gnu.tar.gz" \
      | tar -xz -C /usr/local/bin --strip-components=1 \
    && UV_PYTHON_BIN_DIR=/usr/local/bin uv python install --default "$PYTHON_VERSION"

# nvim's Python language servers, as on the host (uv tool install), but outside the home. Each
# gets an environment of its own, apart from any project's Python: they read a project, they
# don't run in it.
ARG RUFF_VERSION=0.17.4
ARG BASEDPYRIGHT_VERSION=1.40.2
RUN UV_TOOL_DIR=/opt/uv/tools UV_TOOL_BIN_DIR=/usr/local/bin \
      uv tool install "ruff==$RUFF_VERSION" \
    && UV_TOOL_DIR=/opt/uv/tools UV_TOOL_BIN_DIR=/usr/local/bin \
      uv tool install "basedpyright==$BASEDPYRIGHT_VERSION" \
    && rm -rf /root/.cache/uv

# lua-language-server, for editing nvim's config in a guest. A release, which runs from its own
# directory (its scripts sit next to the binary) and by default writes its log and cache there
# too: the wrapper sends those to the home, since the guest's user can't write here.
ARG LUA_LS_VERSION=3.19.2
RUN arch=$(uname -m | sed 's/aarch64/arm64/; s/x86_64/x64/') \
    && mkdir /opt/lua-language-server \
    && curl -fsSL "https://github.com/LuaLS/lua-language-server/releases/download/$LUA_LS_VERSION/lua-language-server-$LUA_LS_VERSION-linux-$arch.tar.gz" \
      | tar -xz -C /opt/lua-language-server \
    && printf '%s\n' '#!/bin/sh' \
      'exec /opt/lua-language-server/bin/lua-language-server \' \
      '  --logpath="$HOME/.cache/lua-language-server/log" \' \
      '  --metapath="$HOME/.cache/lua-language-server/meta" "$@"' > /usr/local/bin/lua-language-server \
    && chmod 755 /usr/local/bin/lua-language-server

# penyero's client and relay go here, system-wide, once they exist (github.com/nandilugio/morrocoy, penyero/).

USER cayo
