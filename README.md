# WebSocket Demo on Kubernetes

Simple WebSocket server and Next.js client running on a local kind cluster with podman.

## What it does

- WebSocket server sends delayed responses (2-second intervals)
- Next.js client shows loading states with emoji indicators (⏳ ✅)
- Both services run as separate pods in Kubernetes

## Requirements

- podman
- kind
- kubectl
- `KIND_EXPERIMENTAL_PROVIDER=podman` environment variable

## Run

```bash
./setup.sh
```

## Access

- Next.js app: http://localhost:30000
- WebSocket server: ws://localhost:30001

## Clean up

```bash
./cleanup.sh
```
