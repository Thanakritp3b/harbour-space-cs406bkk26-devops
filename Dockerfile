# Stage 1: build a static Go binary
FROM golang:1.27.3 AS build
WORKDIR /src
COPY main.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -o main main.go

# Stage 2: small final image (about 11MB). busybox gives wget for the HEALTHCHECK
FROM busybox:1.36-musl
COPY --from=build /src/main /main
EXPOSE 4444
HEALTHCHECK --interval=10s --timeout=2s CMD wget -qO- http://localhost:4444/ || exit 1
ENTRYPOINT ["/main"]
