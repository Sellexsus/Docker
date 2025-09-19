    FROM golang:1.22-bullseye AS builder
    WORKDIR /src
    
 
    COPY go.mod go.sum ./
    RUN --mount=type=cache,target=/go/pkg/mod go mod download
    
   
    COPY . .
    
    
    RUN --mount=type=cache,target=/go/pkg/mod \
        --mount=type=cache,target=/root/.cache/go-build \
        CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
        go build -trimpath -ldflags="-s -w" -o /app/parcel ./
    
  
    FROM alpine:3.20
    RUN addgroup -S app && adduser -S app -G app
    WORKDIR /app
    
    
    RUN apk add --no-cache ca-certificates tzdata
    ENV TZ=Europe/Moscow
    
    
    COPY --from=builder /app/parcel /app/parcel
    
    USER app
    ENTRYPOINT ["/app/parcel"]
    