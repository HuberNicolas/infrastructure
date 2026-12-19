# syntax=docker/dockerfile:1
# Hermes Agent with Claude Code, so Hermes can delegate coding to Claude Code signed in with the owner's own Claude
# subscription (claude setup-token). Built from this folder as context.
#
# The git guard and its policy live in /etc/claude-code, the managed settings directory of Claude Code on Linux,
# owned by root: the agent (UID 10000) can read but not change or disable them. The policy lets Claude Code run shell
# commands and edit files without asking (it runs unattended, inside this isolated container); deny rules and the
# guard hook still apply first. See docs/hermes-agent.md.
#
# Calendar tools: the CalDAV MCP server (caldav-mcp) and the oev public transport lookup, see docs/hermes-calendar.md.

FROM nousresearch/hermes-agent:v0.21.6

# A failing command in a pipe (checksum check, version check) must fail the build, not only the last command
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG CLAUDE_CODE_VERSION=2.1.312
ARG GH_VERSION=2.103.3
ARG CALDAV_MCP_VERSION=0.2.2
# herdr publishes no checksum file: the hash is GitHub's digest of the release asset (gh release view --json assets)
ARG HERDR_VERSION=0.9.5
ARG HERDR_SHA256=14d9e8bc8b4a9e0118d77c32266f76d461f09b40342eb23752960bd89f59929d

# The base image starts as root: its init (s6) sets up the volume and drops to the hermes user
# hadolint ignore=DL3002,DL3008
RUN apt-get update \
 && apt-get install -y --no-install-recommends tmux \
 && rm -rf /var/lib/apt/lists/*

# The image's npm installs globals outside PATH, so /usr/local puts `claude` in /usr/local/bin. npm 12 blocks install
# scripts by default; Claude Code's postinstall puts its native binary in place
RUN npm install -g --prefix /usr/local --allow-scripts=@anthropic-ai/claude-code \
    "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
 && npm cache clean --force

# CalDAV MCP server for the calendar tools. Pinned and installed in the image, never fetched at runtime (no bare npx);
# dependabot does not track npm globals, so a new version is a manual bump. No install scripts needed
RUN npm install -g --prefix /usr/local --ignore-scripts "@ni-c/caldav-mcp@${CALDAV_MCP_VERSION}" \
 && npm cache clean --force

# GitHub CLI from its release, checked against the published checksums. cd instead of WORKDIR keeps the image's
# working directory unchanged
# hadolint ignore=DL3003
RUN cd /tmp \
 && curl -fsSLO "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_amd64.tar.gz" \
 && curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_checksums.txt" \
    | grep "gh_${GH_VERSION}_linux_amd64.tar.gz" | sha256sum -c - \
 && tar -xzf "gh_${GH_VERSION}_linux_amd64.tar.gz" \
 && install -m 755 "gh_${GH_VERSION}_linux_amd64/bin/gh" /usr/local/bin/gh \
 && rm -rf /tmp/gh_*

# herdr, a terminal multiplexer for coding agents, from its release, checked against the pinned hash. It lies in
# /usr/local/bin, owned by root: its self-update cannot replace it, a new version comes with a new image
RUN curl -fsSL -o /usr/local/bin/herdr \
    "https://github.com/herdrdev/herdr/releases/download/v${HERDR_VERSION}/herdr-linux-x86_64" \
 && printf '%s  %s\n' "${HERDR_SHA256}" /usr/local/bin/herdr > /tmp/herdr.sha256 \
 && sha256sum -c /tmp/herdr.sha256 \
 && rm /tmp/herdr.sha256 \
 && chmod 755 /usr/local/bin/herdr

# Setup helpers: tokens are typed in hidden, never passed as arguments (see docs/hermes-agent.md)
COPY --chmod=755 bin/ /usr/local/bin/

COPY --chmod=644 claude/managed-settings.json /etc/claude-code/managed-settings.json
COPY --chmod=755 claude/hooks/git_guard.py /etc/claude-code/hooks/git_guard.py
COPY --chmod=644 claude/hooks/git_guard_test.py /tmp/git_guard_test.py
COPY tests/ /tmp/oev-tests/

# COPY --chmod also applies to the directories it creates; the hermes user must be able to enter them.
# A broken guard must never ship
RUN chmod 755 /etc/claude-code /etc/claude-code/hooks \
 && cp /tmp/git_guard_test.py /etc/claude-code/hooks/ \
 && /usr/bin/python3 /etc/claude-code/hooks/git_guard_test.py \
 && rm /etc/claude-code/hooks/git_guard_test.py /tmp/git_guard_test.py \
 && /usr/bin/python3 /tmp/oev-tests/oev_test.py \
 && rm -rf /tmp/oev-tests \
 && claude --version && gh --version && tmux -V && herdr --version \
 && test -x /usr/local/bin/caldav-mcp \
 && npm ls -g --prefix /usr/local @ni-c/caldav-mcp | grep "${CALDAV_MCP_VERSION}" \
 && oev --help >/dev/null
