FROM golang:1.24-alpine AS builder
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/payments ./cmd/api

FROM gcr.io/distroless/static-debian12:nonroot AS prod
COPY --from=builder --chown=nonroot:nonroot /out/payments /payments
USER nonroot
EXPOSE 4004
ENTRYPOINT ["/payments"]
