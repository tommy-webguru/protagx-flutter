FROM ubuntu:22.04

# Install dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

# Set environment variables for Flutter
ENV FLUTTER_HOME=/flutter
ENV PATH="$FLUTTER_HOME/bin:$PATH"
ENV FLUTTER_ROOT=$FLUTTER_HOME
ENV FLUTTER_VERSION=stable

# Install Flutter
RUN git clone https://github.com/flutter/flutter.git $FLUTTER_HOME
WORKDIR $FLUTTER_HOME
RUN git checkout stable

# Create a non-root user early
RUN useradd -ms /bin/bash appuser

# Change ownership of Flutter directory immediately after installation
RUN chown -R appuser:appuser /flutter

# Pre-download Flutter dependencies and set up the environment
USER appuser
RUN flutter precache --web
RUN flutter doctor --android-licenses || true

# Set working directory
WORKDIR /home/appuser/app

# Copy project files into container
COPY --chown=appuser:appuser . .

# List contents of home and app directories
RUN ls -l /home
RUN ls -l /home/appuser
RUN ls -l /home/appuser/app
RUN ls -l /home/appuser/app/assets

# Configure Git safe directory for Flutter
RUN git config --global --add safe.directory /flutter

# Get dependencies and build
RUN flutter pub get
RUN flutter build web

# List contents of the build output
RUN ls -l /home/appuser/app/build
RUN ls -l /home/appuser/app/build/web

# Stage 2: Serve via BusyBox
FROM busybox
COPY --from=0 /home/appuser/app/build/web /web
EXPOSE 3000
CMD httpd -f -p 3000 -h /web
