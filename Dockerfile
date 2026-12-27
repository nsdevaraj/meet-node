# The LittleA Meet node, alone in an image, made of the packages beside this:
#
#   docker build -t littlea-meet-node .
#
# README.md says how to run it.
FROM alpine:3 AS unpack
COPY packages/ /packages/
RUN set -e; cd /packages; \
    package="$(ls littlea-meet-node-*-linux-"$(uname -m)".tar.gz)"; \
    sha256sum -c "$package.sha256"; \
    tar -xzf "$package" -C /tmp; \
    mkdir -p /root-of-it/data; \
    cp /tmp/littlea-meet-node-*/la-meet-node /tmp/littlea-meet-node-*/THIRD_PARTY_*.txt /root-of-it/; \
    chown -R 65532:65532 /root-of-it/data

# Nothing but the program and a folder for its key.
FROM scratch
COPY --from=unpack /root-of-it/ /
USER 65532:65532
VOLUME /data
EXPOSE 7443/tcp 7443/udp
ENTRYPOINT ["/la-meet-node", "--key-file", "/data/node.key"]
