#!/bin/bash

echo "Creating local registry..."
if [ "$(podman inspect -f '{{.State.Running}}' kind-registry 2>/dev/null || true)" != 'true' ]; then
  podman run -d --restart=always -p "127.0.0.1:5001:5000" --name kind-registry registry:2
fi

echo "Creating kind cluster..."
kind create cluster --config=kind-config.yaml --name=websocket-demo

echo "Registry running on localhost:5001"

echo "Waiting for cluster to be ready..."
kubectl wait --for=condition=ready node --all --timeout=60s

echo "Documenting local registry..."
kubectl apply -f - <<EOF
apiVersion: v1
kind: ConfigMap
metadata:
  name: local-registry-hosting
  namespace: kube-public
data:
  localRegistryHosting.v1: |
    host: "localhost:5001"
    hostFromContainerRuntime: "host.containers.internal:5001"
    help: "https://kind.sigs.k8s.io/docs/user/local-registry/"
EOF

echo "Building container images..."
podman build -f ./websocket-server/Containerfile -t localhost:5001/websocket-server:latest ./websocket-server
podman build -f ./nextjs-app/Containerfile -t localhost:5001/nextjs-app:latest ./nextjs-app

echo "Testing registry connectivity..."
curl -f http://localhost:5001/v2/ || (echo "Registry not accessible" && exit 1)

echo "Pushing images to local registry..."
podman push --tls-verify=false localhost:5001/websocket-server:latest
podman push --tls-verify=false localhost:5001/nextjs-app:latest

echo "Verifying images in registry..."
curl -f http://localhost:5001/v2/websocket-server/tags/list
curl -f http://localhost:5001/v2/nextjs-app/tags/list

echo "Deploying to Kubernetes..."
kubectl apply -f k8s/

echo "Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app=websocket-server --timeout=120s
kubectl wait --for=condition=ready pod -l app=nextjs-app --timeout=120s

echo "Setup complete!"
echo "Next.js app: http://localhost:30000"
echo "WebSocket server: ws://localhost:30001"
