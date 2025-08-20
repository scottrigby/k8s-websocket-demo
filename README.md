# WebSocket Demo on Kubernetes

Simple WebSocket server and Next.js client running on a local kind cluster with podman.

## What it does

- WebSocket server sends delayed responses (2-second intervals)
- Next.js client shows loading states with emoji indicators (⏳ ✅)
- Both services run as separate pods in Kubernetes
- Supports both kubectl and Helm deployment methods

## Requirements

- podman
- kind
- kubectl
- helm (for Helm deployment option)
- `KIND_EXPERIMENTAL_PROVIDER=podman` environment variable

## Usage

### 1. Setup cluster and build images
```bash
./demo.sh setup
```

### 2. Deploy (choose one)
```bash
# Deploy with kubectl
./demo.sh kubectl

# OR deploy with Helm
./demo.sh helm
```

### 3. Access the demo
- Next.js app: http://localhost:30000
- WebSocket server: ws://localhost:30001

### 4. Clean up
```bash
./demo.sh cleanup
```

## Project Structure

```
deploy/
├── kind/           # Kind cluster configuration
├── helm/           # Helm chart (websocket-demo)
├── kubectl/        # Kubernetes manifests
└── container/      # Containerfiles
```
