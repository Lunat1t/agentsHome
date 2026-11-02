# syntax=docker/dockerfile:1
# Agent sandbox image: same skills and rules as the host, isolated toolchain.
FROM node:22-bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git python3 python3-pip ripgrep jq \
 && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash agent
COPY entrypoint.sh /usr/local/bin/agent-entrypoint
RUN chmod +x /usr/local/bin/agent-entrypoint

USER agent
WORKDIR /work
ENV AGENT_HOME=/agent-home

ENTRYPOINT ["/usr/local/bin/agent-entrypoint"]
CMD ["bash"]
