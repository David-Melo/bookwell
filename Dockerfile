FROM ubuntu:24.04

# Set timezone to US Eastern
ENV TZ=America/New_York
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# System packages: basics + zsh + modern CLI tools
RUN apt-get update && \
    apt-get install -y \
        curl git ca-certificates \
        build-essential \
        zsh \
        ripgrep \
        fd-find \
        jq \
        htop \
        unzip wget \
        && rm -rf /var/lib/apt/lists/*

# Install Docker CLI + Compose from Docker's official repo (includes compose by default)
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc && \
    chmod a+r /etc/apt/keyrings/docker.asc && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list && \
    apt-get update && \
    apt-get install -y docker-ce-cli docker-compose-plugin && \
    rm -rf /var/lib/apt/lists/*

# Install fzf via git (includes proper shell integration)
RUN git clone --depth 1 https://github.com/junegunn/fzf.git /root/.fzf && \
    /root/.fzf/install --all --no-bash --no-fish

# Install nvm
ENV NVM_DIR="/root/.nvm"
RUN curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash

# Install Oh My Zsh (unattended)
RUN sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# Install Powerlevel10k theme
RUN git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
    /root/.oh-my-zsh/custom/themes/powerlevel10k

# Install zsh plugins
RUN git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
    /root/.oh-my-zsh/custom/plugins/zsh-autosuggestions && \
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting \
    /root/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting

# Configure .zshrc: p10k instant prompt + theme + plugins + nvm
RUN sed -i '1i\# Enable Powerlevel10k instant prompt\nif [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then\n  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"\nfi\n' /root/.zshrc && \
    sed -i 's/ZSH_THEME="robbyrussell"/ZSH_THEME="powerlevel10k\/powerlevel10k"/' /root/.zshrc && \
    sed -i 's/plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' /root/.zshrc && \
    echo '' >> /root/.zshrc && \
    echo '# nvm setup' >> /root/.zshrc && \
    echo 'export NVM_DIR="$HOME/.nvm"' >> /root/.zshrc && \
    echo '[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"' >> /root/.zshrc && \
    echo '[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"' >> /root/.zshrc && \
    echo '' >> /root/.zshrc && \
    echo '# Load Powerlevel10k config' >> /root/.zshrc && \
    echo '[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh' >> /root/.zshrc

# Install Claude CLI
RUN curl -fsSL https://claude.ai/install.sh | bash
RUN echo 'export PATH="$HOME/.local/bin:$PATH"' >> /root/.zshrc

# Install Node LTS via nvm
RUN bash -c "source $NVM_DIR/nvm.sh && nvm install --lts"

# Install Yarn (v1 Classic)
RUN bash -c "source $NVM_DIR/nvm.sh && npm install -g yarn"

# Set zsh as default shell
RUN chsh -s $(which zsh)
SHELL ["/bin/zsh", "-c"]

WORKDIR /workspace

CMD ["/bin/zsh"]
