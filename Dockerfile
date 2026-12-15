FROM debian:bookworm-slim AS flutter-build

ARG FLUTTER_VERSION=3.47.9
ENV PATH="/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:${PATH}"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
      ca-certificates curl git libglu1-mesa tar unzip xz-utils zip \
    && rm -rf /var/lib/apt/lists/*

RUN curl --fail --location --silent --show-error \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
      --output /tmp/flutter.tar.xz \
    && tar -xJf /tmp/flutter.tar.xz -C /opt \
    && rm /tmp/flutter.tar.xz

WORKDIR /src/app
COPY app/pubspec.yaml app/pubspec.lock ./
RUN git config --global --add safe.directory /opt/flutter \
    && flutter config --enable-web --no-analytics \
    && flutter precache --web \
    && flutter pub get --enforce-lockfile
COPY app/ ./
RUN flutter build web --release

FROM dart:3.13.7 AS server-build
WORKDIR /opt/server
COPY server/pubspec.yaml server/pubspec.lock ./
RUN dart pub get --enforce-lockfile
COPY server/ ./
# Use the SQLite library shipped in the container so startup works offline.
RUN sqlite_library="$(ldconfig -p | awk '/libsqlite3\.so\.0 / {print $NF; exit}')" \
    && test -n "$sqlite_library" \
    && printf '\nhooks:\n  user_defines:\n    sqlite3:\n      source: system\n      name: %s\n' "$sqlite_library" >> pubspec.yaml

FROM server-build AS runtime
WORKDIR /opt/server
COPY --from=flutter-build /src/app/build/web/ /opt/web/

ENV ISO29110_BIND_ADDRESS=0.0.0.0 \
    ISO29110_PORT=8080 \
    ISO29110_EVIDENCE_DIR=/data/datos.sqlite.evidences

EXPOSE 8080
VOLUME ["/data"]
CMD ["dart", "run", "bin/serve.dart", "/data/datos.sqlite", "/opt/web"]
