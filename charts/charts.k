import helm

charts: helm.Charts = {
    kubelet_csr_approver: {
        chart = "kubelet-csr-approver"
        repoURL = "https://postfinance.github.io/kubelet-csr-approver"
        targetRevision = "1.2.13"
        schemaGenerator = "AUTO"
    }
    cilium: {
        chart = "cilium"
        repoURL = "https://helm.cilium.io"
        targetRevision = "1.18.7"
        schemaGenerator = "VALUE-INFERENCE"
        crdGenerator = "PATH"
        crdPaths = [
            "https://doc.crds.dev/raw/github.com/cilium/cilium"
        ]
    }
    tetragon: {
        chart = "tetragon"
        repoURL = "https://helm.cilium.io"
        targetRevision = "1.6.1"
        schemaGenerator = "VALUE-INFERENCE"
        crdGenerator = "PATH"
        crdPaths = [
            "https://doc.crds.dev/raw/github.com/cilium/tetragon"
        ]
    }
    external_secrets: {
        chart = "external-secrets"
        repoURL = "https://charts.external-secrets.io/"
        targetRevision = "2.2.0"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
        values: {
            crds: {
                conversion: {
                    enabled = False
                }
            }
        }
    }
    argo_cd: {
        chart = "argo-cd"
        repoURL = "https://argoproj.github.io/argo-helm"
        targetRevision = "10.20.14"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    grafana_operator: {
        chart = "grafana-operator"
        repoURL = "oci://ghcr.io/grafana/helm-charts/grafana-operator"
        targetRevision = "v5.20.0"
        schemaGenerator = "AUTO"
        values: {
            rbac: {
                create = False
            }
        }
    }
    descheduler: {
        chart = "descheduler"
        repoURL = "https://kubernetes-sigs.github.io/descheduler/"
        targetRevision = "0.35.1"
        schemaGenerator = "AUTO"
    }
    metrics_server: {
        chart = "metrics-server"
        repoURL = "https://kubernetes-sigs.github.io/metrics-server/"
        targetRevision = "3.13.0"
        schemaGenerator = "AUTO"
    }
    cert_manager: {
        chart = "cert-manager"
        repoURL = "https://charts.jetstack.io"
        targetRevision = "v1.20.1"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
        values: {
            crds: {
                enabled = True
            }
        }
    }
    dragonfly_operator: {
        chart = "dragonfly-operator"
        repoURL = "oci://ghcr.io/dragonflydb/dragonfly-operator/helm/dragonfly-operator"
        targetRevision = "v1.5.0"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    external_dns: {
        chart = "external-dns"
        repoURL = "https://kubernetes-sigs.github.io/external-dns/"
        targetRevision = "1.20.0"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    cloudnative_pg: {
        chart = "cloudnative-pg"
        repoURL = "https://cloudnative-pg.io/charts/"
        targetRevision = "0.28.0"
        schemaGenerator = "VALUE-INFERENCE"
        crdGenerator = "TEMPLATE"
    }
    openebs: {
        chart = "openebs"
        repoURL = "https://openebs.github.io/openebs"
        targetRevision = "4.3.3"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    seaweedfs: {
        chart = "seaweedfs"
        repoURL = "https://seaweedfs.github.io/seaweedfs/helm"
        targetRevision = "4.18.0"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    loki: {
        chart = "loki"
        repoURL = "https://grafana.github.io/helm-charts"
        targetRevision = "6.55.0"
        schemaGenerator = "VALUE-INFERENCE"
        crdGenerator = "NONE"
    }
    tempo: {
        chart = "tempo-distributed"
        repoURL = "https://grafana-community.github.io/helm-charts"
        targetRevision = "2.9.0"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    mimir: {
        chart = "mimir-distributed"
        repoURL = "https://grafana.github.io/helm-charts"
        targetRevision = "6.0.6"
        schemaGenerator = "NONE"
        crdGenerator = "NONE"
    }
    k8s_monitoring: {
        chart = "k8s-monitoring"
        repoURL = "https://grafana.github.io/helm-charts"
        targetRevision = "4.0.0"
        schemaGenerator = "VALUE-INFERENCE"
        crdGenerator = "TEMPLATE"
        values: {
            cluster: {name = "kcl"}
            destinations: {
                mimir: {"type" = "prometheus"}
            }
            collectors: {
                prometheusOperator: {enabled = True}
            }
            prometheusOperatorObjects: {
                enabled = True
            }
        }
    }
    prometheus_operator_crds: {
        chart = "prometheus-operator-crds"
        repoURL = "https://prometheus-community.github.io/helm-charts"
        # appVersion v0.86.2 -- pinned to match the CRDs on the clusters.
        # k8s-monitoring v4 does not bundle these; this chart owns them in GitOps.
        targetRevision = "24.0.2"
        schemaGenerator = "AUTO"
        crdGenerator = "NONE"
        values: {
            crds: {
                # Argo CD must never prune or delete these CRDs: doing so
                # cascade-deletes every ServiceMonitor/Prometheus/Alertmanager
                # CR on the cluster. Stamp the guard on all of them.
                annotations: {
                    "argocd.argoproj.io/sync-options" = "Prune=false,Delete=false"
                }
            }
        }
    }
    grafana_pdc_agent: {
        chart = "pdc-agent"
        repoURL = "https://grafana.github.io/helm-charts"
        targetRevision = "0.0.4"
        schemaGenerator = "AUTO"
        values: {
            cluster = "kcl"
            hostedGrafanaId = "0"
            tokenSecretName = "kcl"
        }
    }
    sonarr: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    radarr: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    configarr: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    prowlarr: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    envoy_gateway: {
        chart = "gateway-helm"
        repoURL = "oci://docker.io/envoyproxy/gateway-helm"
        targetRevision = "1.7.1"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    spegel: {
        chart = "spegel"
        repoURL = "oci://ghcr.io/spegel-org/helm-charts/spegel"
        targetRevision = "0.6.0"
        schemaGenerator = "AUTO"
    }
    reloader: {
        chart = "reloader"
        repoURL = "https://stakater.github.io/stakater-charts"
        targetRevision = "2.2.9"
        schemaGenerator = "VALUE-INFERENCE"
    }
    homepage: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    adguard: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "NONE"
    }
    robusta: {
        chart = "robusta"
        repoURL = "https://robusta-charts.storage.googleapis.com"
        targetRevision = "0.29.2"
        schemaGenerator = "AUTO"
        values: {
            clusterName = "kcl"
            sinksConfig = [{
                robusta_sink: {name = "robusta_ui_sink"}
            }]
        }
    }
    tcpm: {
        chart = "twitch-channel-points-miner"
        repoURL = "https://jacobcolvin.com/helm-charts/"
        targetRevision = "0.1.0"
        schemaGenerator = "AUTO"
    }
    volsync: {
        chart = "volsync"
        repoURL = "https://backube.github.io/helm-charts/"
        targetRevision = "0.15.0"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    securecodebox: {
        chart = "operator"
        repoURL = "oci://ghcr.io/securecodebox/helm/operator"
        targetRevision = "5.2.0"
        schemaGenerator = "AUTO"
        crdGenerator = "AUTO"
    }
    securecodebox_kube_hunter: {
        chart = "kube-hunter"
        repoURL = "oci://ghcr.io/securecodebox/helm/kube-hunter"
        targetRevision = "5.2.0"
        schemaGenerator = "AUTO"
    }
    securecodebox_nmap: {
        chart = "nmap"
        repoURL = "oci://ghcr.io/securecodebox/helm/nmap"
        targetRevision = "5.2.0"
        schemaGenerator = "AUTO"
    }
    securecodebox_generic_webhook: {
        chart = "generic-webhook"
        repoURL = "oci://ghcr.io/securecodebox/helm/generic-webhook"
        targetRevision = "5.2.0"
        schemaGenerator = "AUTO"
    }
    webhook: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    osrs_ge_exporter: {
        chart = "osrs-ge-exporter"
        repoURL = "https://jacobcolvin.com/helm-charts/"
        targetRevision = "0.4.0"
        schemaGenerator = "AUTO"
    }
    wakatime_exporter: {
        chart = "wakatime-exporter"
        repoURL = "https://jacobcolvin.com/helm-charts/"
        targetRevision = "0.1.1"
        schemaGenerator = "AUTO"
    }
    readme_updater: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    opencloud: {
        chart = "opencloud"
        repoURL = "https://jacobcolvin.com/helm-charts"
        targetRevision = "0.2.3"
        schemaGenerator = "AUTO"
        crdGenerator = "NONE"
    }
    nack: {
        chart = "nack"
        repoURL = "https://nats-io.github.io/k8s/helm/charts/"
        targetRevision = "0.33.2"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    nats: {
        chart = "nats"
        repoURL = "https://nats-io.github.io/k8s/helm/charts/"
        targetRevision = "2.12.6"
        schemaGenerator = "AUTO"
    }
    qbittorrent: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    crossplane: {
        chart = "crossplane"
        repoURL = "https://charts.crossplane.io/stable"
        targetRevision = "2.2.0"
        schemaGenerator = "AUTO"
        crdGenerator = "PATH"
        crdPaths = [
            "https://doc.crds.dev/raw/github.com/crossplane/crossplane@v2.2.0"
        ]
    }
    opentofu: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "NONE"
        crdGenerator = "PATH"
        crdPaths = [
            "https://raw.githubusercontent.com/upbound/provider-opentofu/refs/tags/v1.1.1/package/crds/opentofu.m.upbound.io_clusterproviderconfigs.yaml"
            "https://raw.githubusercontent.com/upbound/provider-opentofu/refs/tags/v1.1.1/package/crds/opentofu.m.upbound.io_providerconfigs.yaml"
            "https://raw.githubusercontent.com/upbound/provider-opentofu/refs/tags/v1.1.1/package/crds/opentofu.m.upbound.io_workspaces.yaml"
        ]
    }
    truecommand: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    rustdesk: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "NONE"
    }
    restic: {
        chart = "app-template"
        repoURL = "oci://ghcr.io/bjw-s-labs/helm/app-template"
        targetRevision = "4.6.2"
        schemaGenerator = "AUTO"
    }
    dagger_helm: {
        chart = "dagger-helm"
        repoURL = "oci://registry.dagger.io/dagger-helm"
        targetRevision = "0.20.6"
        schemaGenerator = "AUTO"
    }
    gha_runner_scale_set_controller: {
        chart = "gha-runner-scale-set-controller"
        repoURL = "oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller"
        targetRevision = "0.14.1"
        schemaGenerator = "AUTO"
        crdGenerator = "TEMPLATE"
    }
    gha_runner_scale_set: {
        chart = "gha-runner-scale-set"
        repoURL = "oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set"
        targetRevision = "0.14.1"
        schemaGenerator = "NONE"
        crdGenerator = "NONE"
    }
}
