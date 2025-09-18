# Stage 1: Build Angular frontend
FROM node:22-alpine AS frontend-builder

WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm ci --only=production

COPY frontend/ ./
RUN npm run build

# Stage 2: Build Go backend and serve static files
FROM golang:1.25-alpine AS backend-builder

WORKDIR /app
COPY backend/go.mod ./
RUN go mod download

COPY backend/ ./
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o server ./cmd/server

# Stage 3: Final runtime image
FROM alpine:latest

RUN apk --no-cache add ca-certificates
WORKDIR /root/

# Copy the Go binary
COPY --from=backend-builder /app/server .

# Copy the built Angular files to static directory
COPY --from=frontend-builder /app/frontend/dist/frontend/browser ./static

EXPOSE 3000

CMD ["./server"]