{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ansible
    awscli2
    k9s
    kubectl
    kubernetes
    (lib.lowPrio minikube) # Prefer standalone kubectl over minikube's kubectl alias.
    molecule
    postgresql
    terraform

    (wrapHelm kubernetes-helm {
      plugins = with kubernetes-helmPlugins; [
        helm-diff
        helm-mapkubeapis
        helm-secrets
        helm-unittest
      ];
    })
  ];
}
