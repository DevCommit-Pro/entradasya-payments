FROM golang:1.27.1-alpine AS build

WORKDIR /src

COPY go.mod ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/payments ./cmd/api

FROM gcr.io/distroless/static-debian12:nonroot

COPY --from=build /out/payments /payments

EXPOSE 4004

ENTRYPOINT ["/payments"]