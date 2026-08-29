# Development environment for the Animation Unity project.
#
# Bakes in the exact Unity Editor version the project requires
# (2020.1.15f1, revision 97d0ae02d19d) plus every system library the
# Linux editor and its bundled Roslyn/.NET Core 2.2 compiler need to run
# headless on a modern Ubuntu.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
# Unity's bundled Roslyn ships an old .NET Core 2.2 runtime that only
# understands the OpenSSL 1.1 ABI; tell it which one to load.
ENV CLR_OPENSSL_VERSION_OVERRIDE=1.1
ENV UNITY_VERSION=2020.1.15f1
ENV UNITY_CHANGESET=97d0ae02d19d
ENV UNITY_PATH=/opt/unity/Editor/Unity

# --- System libraries required by the Unity editor (headless) ---
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl xz-utils xvfb \
        libgtk-3-0 libglu1-mesa libgl1 libnss3 libnspr4 libasound2t64 \
        libxtst6 libxss1 libxcursor1 libxrandr2 libxi6 libgbm1 \
        libxcomposite1 libxdamage1 libpango-1.0-0 libcairo2 \
        libcups2t64 libdbus-1-3 libssl3 libicu74 \
    && rm -rf /var/lib/apt/lists/*

# --- OpenSSL 1.0/1.1 compatibility shims for the bundled .NET Core 2.2 ---
# The Roslyn compiler Unity ships needs the legacy libssl to compute build
# hashes. These are not in the Ubuntu 24.04 repos, so pull the archived debs.
RUN cd /tmp \
    && curl -fsSL -o libssl11.deb \
        "http://archive.ubuntu.com/ubuntu/pool/main/o/openssl/libssl1.1_1.1.1f-1ubuntu2_amd64.deb" \
    && curl -fsSL -o libssl10.deb \
        "http://archive.ubuntu.com/ubuntu/pool/main/o/openssl1.0/libssl1.0.0_1.0.2n-1ubuntu5_amd64.deb" \
    && dpkg -i libssl11.deb \
    && dpkg-deb -x libssl10.deb /tmp/ssl10 \
    && cp /tmp/ssl10/usr/lib/x86_64-linux-gnu/libssl.so.1.0.0 /usr/lib/x86_64-linux-gnu/ \
    && cp /tmp/ssl10/usr/lib/x86_64-linux-gnu/libcrypto.so.1.0.0 /usr/lib/x86_64-linux-gnu/ \
    && ldconfig \
    && rm -rf /tmp/libssl11.deb /tmp/libssl10.deb /tmp/ssl10

# --- Unity Editor 2020.1.15f1 (Linux) ---
RUN mkdir -p /opt/unity \
    && curl -fSL -o /tmp/Unity.tar.xz \
        "https://download.unity3d.com/download_unity/${UNITY_CHANGESET}/LinuxEditorInstaller/Unity.tar.xz" \
    && tar -xf /tmp/Unity.tar.xz -C /opt/unity \
    && rm -f /tmp/Unity.tar.xz

# Let Unity's bundled Roslyn run without a system ICU package.
RUN printf '%s\n' \
    '{' \
    '  "runtimeOptions": {' \
    '    "configProperties": {' \
    '      "System.GC.Server": true,' \
    '      "System.Globalization.Invariant": true' \
    '    }' \
    '  }' \
    '}' > /opt/unity/Editor/Data/Tools/Roslyn/csc.runtimeconfig.json

# The base image already provides the non-root "ubuntu" user (uid 1000).
USER ubuntu
