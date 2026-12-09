FROM golang:1.26-alpine AS builder
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/payments ./cmd/api
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/healthcheck ./cmd/healthcheck

FROM gcr.io/distroless/static-debian12:nonroot AS prod
COPY --from=builder --chown=nonroot:nonroot /out/payments /payments
COPY --from=builder --chown=nonroot:nonroot /out/healthcheck /healthcheck
USER nonroot
EXPOSE 4004
ENTRYPOINT ["/payments"]
