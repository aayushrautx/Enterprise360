# syntax=docker/dockerfile:1
ARG KEYCLOAK_VERSION=26.8.2

FROM quay.io/keycloak/keycloak:${KEYCLOAK_VERSION} AS base

# ---------- dev: config and realms are bind-mounted by compose ----------
FROM base AS dev
RUN mkdir -p /opt/keycloak/data/log /opt/keycloak/data/import
ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start-dev", "--import-realm"]

# ---------- prod build: bake build-time options ----------
FROM base AS builder
COPY config/keycloak-prod.conf /opt/keycloak/conf/keycloak.conf
RUN mkdir -p /opt/keycloak/data/log && /opt/keycloak/bin/kc.sh build

FROM base AS prod
COPY --from=builder --chown=1000:0 /opt/keycloak/ /opt/keycloak/
# Bake realm into the image; Keycloak skips import if realm already exists
COPY --chown=1000:0 realms/ /opt/keycloak/data/import/
USER 1000
ENTRYPOINT ["/opt/keycloak/bin/kc.sh"]
CMD ["start", "--optimized", "--import-realm"]
