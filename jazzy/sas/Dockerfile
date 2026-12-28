FROM ghcr.io/marinholab/ros:jazzy
SHELL ["/bin/bash", "-c"]
ENV BASH_ENV="/etc/bash_env"

# Update apt-get
RUN apt-get update -q \
    && apt-get install -y libxcb-cursor-dev \
    && apt-get upgrade -y \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Update dqrobotics to latest version
RUN python3 -m pip install --upgrade dqrobotics --break-system-packages
# The apt scipy (python3-scipy) is built for numpy 1 and fails to import under the pip numpy 2 that
# dqrobotics brings ("numpy.core.multiarray failed to import"), which breaks, e.g., sas_datalogger.
# Install a scipy built for numpy 2 over it (pip cannot uninstall Debian's, and numpy is already there).
RUN python3 -m pip install "scipy>=1.14" --ignore-installed --no-deps --break-system-packages
# The same for the apt matplotlib (python3-matplotlib). Its mpl_toolkits is always found before pip's and does not
# work with the new matplotlib, so without removing it there are no 3D plots.
RUN python3 -m pip install "matplotlib>=3.9" --ignore-installed --no-deps --break-system-packages \
    && rm -r /usr/lib/python3/dist-packages/mpl_toolkits /usr/lib/python3/dist-packages/matplotlib-*-nspkg.pth
# Install Python graphics stack used throughout sas
RUN python3 -m pip install PyQt6 pyqtgraph PyOpenGL --break-system-packages
## https://github.com/bhowiebkr/laser-level-webcam/issues/28
RUN python3 -m pip install pyqtdarktheme==2.1.0 --ignore-requires-python --break-system-packages

# marinholab packages in PyPI
RUN python3 -m pip install marinholab-sas-core marinholab-solvers-qpoases marinholab-solvers-osqp --break-system-packages

# Run install script
COPY --from=sas_repo jazzy/install.sh /root/sas_install/install.sh
RUN cd ~/sas_install \
    && chmod +x install.sh \
    && bash -c "./install.sh" \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
