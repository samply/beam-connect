# This assumes binaries are present, see COPY directive.

FROM alpine AS chmodder
ARG FEATURE
ARG TARGETARCH
COPY /artifacts/binaries-$TARGETARCH$FEATURE/beam-connect /app/
RUN chmod +x /app/*
# Distroless has no shell to generate the default TLS termination certificate in
RUN apk add --no-cache openssl && mkdir /tls && openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj "/CN=beam-connect" -keyout /tls/key.pem -out /tls/cert.pem

FROM gcr.io/distroless/cc-debian13:nonroot
COPY --from=chmodder --chown=nonroot:nonroot /tls/cert.pem /etc/ssl/certs/ssl-cert-snakeoil.pem
COPY --from=chmodder --chown=nonroot:nonroot /tls/key.pem /etc/ssl/private/ssl-cert-snakeoil.key
ENV TLS_TERMINATION_CERT_PATH=/etc/ssl/certs/ssl-cert-snakeoil.pem
ENV TLS_TERMINATION_KEY_PATH=/etc/ssl/private/ssl-cert-snakeoil.key

COPY --from=chmodder /app/* /usr/local/bin/
ENTRYPOINT [ "/usr/local/bin/beam-connect" ]
