#!/bin/bash

echo "Uninstalling Helm release..."
helm uninstall websocket-demo 2>/dev/null || true

echo "Deleting kind cluster..."
kind delete cluster --name=websocket-demo

echo "Stopping and removing local registry..."
podman stop kind-registry 2>/dev/null || true
podman rm kind-registry 2>/dev/null || true

echo "Removing built images..."
podman rmi localhost:5001/websocket-server:latest 2>/dev/null || true
podman rmi localhost:5001/nextjs-app:latest 2>/dev/null || true

echo "Cleanup complete!"
