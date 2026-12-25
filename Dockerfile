# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM ghcr.io/openasy/base-build:0.1.0 AS build
COPY . .
# /recordings is shared with Egress, which writes the files as another user; Meet reads and deletes them.
RUN --mount=type=cache,target=/root/.npm openasy-build && mkdir -m 0777 /out/recordings

# Node runs the TypeScript sources directly; only production dependencies are copied.
FROM ghcr.io/openasy/base:0.1.0
COPY --from=build /out /
# Everything that is written goes to /data, so the root filesystem can be read-only (ADR 0022). Recordings, when the
# file allows them, go to /recordings.
ENV MEET_DB=/data/meet.db
VOLUME /data
EXPOSE 8080
