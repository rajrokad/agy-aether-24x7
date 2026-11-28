FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Kolkata \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

RUN apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends \
        ca-certificates curl wget gnupg git unzip rsync jq zstd ffmpeg \
        python3 python3-pip python3-venv \
        xvfb xauth dbus-x11 gnome-keyring libsecret-1-0 libsecret-tools \
        fonts-liberation fonts-dejavu fontconfig \
        libnss3 libgbm1 libxss1 libxtst6 libatk1.0-0 libatk-bridge2.0-0 \
        libcups2 libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 \
        libxrandr2 libgtk-3-0 libasound2 libpango-1.0-0 libcairo2 libxshmfence1 && \
    mkdir -pm755 /etc/apt/keyrings && \
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor --yes -o /etc/apt/keyrings/nodesource.gpg && \
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" > /etc/apt/sources.list.d/nodesource.list && \
    apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends nodejs && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 -s /bin/bash user && \
    mkdir -p /opt/aether-browser /home/user/app /home/user/antigravity_hub /home/user/runtime /content /tmp/.X11-unix && \
    chmod 1777 /tmp/.X11-unix && \
    chown -R user:user /opt/aether-browser /home/user /content

USER user
WORKDIR /home/user/app
ENV HOME=/home/user \
    USER=user \
    PATH="/home/user/.local/bin:/usr/local/bin:/usr/bin:/bin" \
    PYTHONUNBUFFERED=1 \
    AGY_HUB_DIR="/home/user/antigravity_hub" \
    AGY_RUNTIME_DIR="/home/user/runtime"

RUN curl -LsSf https://astral.sh/uv/install.sh | sh && \
    curl -fsSL https://antigravity.google/cli/install.sh | bash && \
    agy --version && \
    pip3 install --no-cache-dir --user \
        fastapi "uvicorn[standard]" requests pillow numpy edge-tts opencv-python-headless

COPY --chown=user:user cloud_studio_server.py /home/user/app/cloud_studio_server.py
RUN python3 /home/user/app/cloud_studio_server.py --install-aether

EXPOSE 7860
CMD ["python3", "/home/user/app/cloud_studio_server.py"]
