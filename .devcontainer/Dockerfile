FROM mcr.microsoft.com/devcontainers/base:debian

# Install system dependencies
RUN apt-get update && \
    apt-get install -y curl gpg

# Set the desired R version
ENV R_VERSION=4.4.3

# Download and install R from Posit's repository
RUN curl -LO https://cdn.rstudio.com/r/debian-12/pkgs/r-${R_VERSION}_1_amd64.deb && \
    apt-get install -y ./r-${R_VERSION}_1_amd64.deb && \
    rm r-${R_VERSION}_1_amd64.deb

ENV PATH="/opt/R/${R_VERSION}/bin:${PATH}"

# Download the latest installer
ADD https://astral.sh/uv/install.sh /uv-installer.sh

# Run the installer then remove it
RUN sh /uv-installer.sh && rm /uv-installer.sh

# Install uv and uvx to /usr/local/bin
RUN install -m 755 ~/.local/bin/uv /usr/local/bin/uv \
&& install -m 755 ~/.local/bin/uvx /usr/local/bin/uvx

# Install Quarto
RUN curl -LO https://github.com/quarto-dev/quarto-cli/releases/download/v1.11.9/quarto-1.11.9-linux-amd64.deb && \
    dpkg -i quarto-1.11.9-linux-amd64.deb && \
    rm quarto-1.11.9-linux-amd64.deb
