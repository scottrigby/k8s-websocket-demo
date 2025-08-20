#!/bin/bash

setup() {
    echo "Creating local registry..."
    if [ "$(podman inspect -f '{{.State.Running}}' kind-registry 2>/dev/null || true)" != 'true' ]; then
        podman run -d --restart=always -p "127.0.0.1:5001:5000" --name kind-registry registry:2
    fi

    echo "Creating kind cluster..."
    kind create cluster --config=deploy/kind/kind-config.yaml --name=websocket-demo

    echo "Registry running on localhost:5001"

    echo "Waiting for cluster to be ready..."
    command kubectl wait --for=condition=ready node --all --timeout=60s

    echo "Documenting local registry..."
    command kubectl apply -f - <<EOF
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
    podman build -f deploy/container/websocket-server.Containerfile -t localhost:5001/websocket-server:latest ./websocket-server
    podman build -f deploy/container/nextjs-app.Containerfile -t localhost:5001/nextjs-app:latest ./nextjs-app

    echo "Testing registry connectivity..."
    curl -f http://localhost:5001/v2/ || (echo "Registry not accessible" && exit 1)

    echo "Pushing images to local registry..."
    podman push --tls-verify=false localhost:5001/websocket-server:latest
    podman push --tls-verify=false localhost:5001/nextjs-app:latest

    echo "Verifying images in registry..."
    curl -f http://localhost:5001/v2/websocket-server/tags/list
    curl -f http://localhost:5001/v2/nextjs-app/tags/list

    echo "Setup complete! Images built and pushed to registry."
    echo "Now run either:"
    echo "  ./demo.sh kubectl  (deploy with kubectl)"
    echo "  ./demo.sh helm     (deploy with Helm)"
}

wait_for_pods() {
    echo "Waiting for pods to be ready..."
    command kubectl wait --for=condition=ready pod -l app.kubernetes.io/component=websocket-server --timeout=120s
    command kubectl wait --for=condition=ready pod -l app.kubernetes.io/component=nextjs-app --timeout=120s
}

show_access_info() {
    echo "Deployment complete!"
    echo "Next.js app: http://localhost:30000"
    echo "WebSocket server: ws://localhost:30001"
}

deploy_kubectl() {
    echo "Deploying to Kubernetes with kubectl..."
    command kubectl apply -f deploy/kubectl/
    wait_for_pods
    show_access_info
}

deploy_helm() {
    echo "Deploying to Kubernetes with Helm..."
    command helm install websocket-demo ./deploy/helm
    wait_for_pods
    show_access_info
}

cleanup() {
    echo "Deleting kind cluster..."
    kind delete cluster --name=websocket-demo

    echo "Stopping and removing local registry..."
    podman stop kind-registry 2>/dev/null || true
    podman rm kind-registry 2>/dev/null || true

    echo "Removing built images..."
    podman rmi localhost:5001/websocket-server:latest 2>/dev/null || true
    podman rmi localhost:5001/nextjs-app:latest 2>/dev/null || true

    echo "Cleanup complete!"
}

case "$1" in
    setup)
        setup
        ;;
    kubectl)
        deploy_kubectl
        ;;
    helm)
        deploy_helm
        ;;
    cleanup)
        cleanup
        ;;
    *)
        echo "Usage: $0 {setup|kubectl|helm|cleanup}"
        echo ""
        echo "Commands:"
        echo "  setup   - Create cluster, registry, build and push images"
        echo "  kubectl - Deploy using kubectl manifests"
        echo "  helm    - Deploy using Helm chart"
        echo "  cleanup - Clean up everything"
        exit 1
        ;;
esac
