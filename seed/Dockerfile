# Seed data for one service, copied into the site-config job by an init container.
# The data lives in openg2p-data, under oan-seed/<service>-master and oan-seed/<service>-demo.
# docker build --build-arg SERVICE=<a2c|grievance> --build-arg INCLUDE_DEMO=<true|false> -t <repository>:<tag> seed
FROM alpine:3.20 AS data
ARG OPENG2P_DATA_REPO=https://github.com/Centre-for-Open-Societal-Systems/openg2p-data.git
ARG OPENG2P_DATA_BRANCH=develop
ARG SERVICE
ARG INCLUDE_DEMO=false
RUN test -n "${SERVICE}" || { echo "SERVICE build-arg is required (a2c or grievance)" >&2; exit 1; } \
  && apk add --no-cache git \
  && git clone --depth 1 --branch "${OPENG2P_DATA_BRANCH}" "${OPENG2P_DATA_REPO}" /openg2p-data \
  && mkdir -p /out/master \
  && cp -a "/openg2p-data/oan-seed/${SERVICE}-master/." /out/master/ \
  && if [ "${INCLUDE_DEMO}" = "true" ]; then \
       mkdir -p /out/demo && cp -a "/openg2p-data/oan-seed/${SERVICE}-demo/." /out/demo/; \
     fi

FROM busybox:1.36
ARG SERVICE
ARG INCLUDE_DEMO=false
LABEL org.oan.seed-service="${SERVICE}" \
      org.oan.seed-include-demo="${INCLUDE_DEMO}"
COPY --from=data /out/ /seed/
COPY load.py /seed/load.py
RUN chmod -R a+rX /seed
