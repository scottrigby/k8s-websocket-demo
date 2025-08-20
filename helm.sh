#!/bin/bash

echo "Deploying to Kubernetes with Helm..."
helm install websocket-demo ./helm-chart

echo "Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app=websocket-server --timeout=120s
kubectl wait --for=condition=ready pod -l app=nextjs-app --timeout=120s

echo "Deployment complete!"
echo "Next.js app: http://localhost:30000"
echo "WebSocket server: ws://localhost:30001"