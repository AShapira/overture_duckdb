ARG MAMBA_IMAGE=mambaorg/micromamba:1.5.8
FROM ${MAMBA_IMAGE}

# Create a non-root user and workspace
ARG USERNAME=vscode
ARG USER_UID=1000
ARG USER_GID=1000

# Micromamba base already contains a non-root user, but we ensure a consistent user
USER root
RUN groupadd -g ${USER_GID} ${USERNAME} \
    && useradd -m -s /bin/bash -u ${USER_UID} -g ${USER_GID} ${USERNAME} \
    || true

# Install OS packages commonly needed for dev and geospatial tasks
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    bash-completion \
    ca-certificates \
    curl \
    git \
    git-lfs \
    openssh-client \
    unzip \
    wget \
    # optional: rclone for Google Drive remotes
    rclone \
    && rm -rf /var/lib/apt/lists/*

# Enable Git LFS
RUN git lfs install --system

# Copy environment and create conda env
COPY environment.yml /tmp/environment.yml

# Use micromamba to create env and clean up
RUN micromamba create -y -n gis -f /tmp/environment.yml \
    && micromamba clean -a -y

# Activate by default for all shells
SHELL ["/bin/bash", "-lc"]
RUN echo 'source /usr/local/bin/micromamba.sh' >> /etc/bash.bashrc \
    && echo 'micromamba activate gis' >> /etc/bash.bashrc

# Set up working directory
ENV WORKDIR=/workspace
RUN mkdir -p ${WORKDIR} && chown -R ${USERNAME}:${USERNAME} ${WORKDIR}
WORKDIR ${WORKDIR}

# Expose Jupyter default port
EXPOSE 8888

# Switch to non-root user
USER ${USERNAME}

# Default command: keep container alive for dev, with conda env active
CMD ["bash", "-lc", "echo 'Dev container ready. Conda env: $(conda info --envs | grep gis || true)'; tail -f /dev/null"]

