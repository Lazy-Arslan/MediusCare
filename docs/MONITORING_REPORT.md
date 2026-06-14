# Monitoring & Logging Report — FixWheel

## Stack

| Component | Role | Namespace |
|-----------|------|-----------|
| Prometheus | Metrics collection & alerting | `monitoring` |
| Grafana | Dashboards & visualization | `monitoring` |
| Loki | Log aggregation | `monitoring` |

## Architecture

```
FixWheel Pods ──metrics──► Prometheus ──► Grafana
FixWheel Logs ──────────► Loki ────────► Grafana
Prometheus Alerts ──────► Alertmanager (optional)
```

## Metrics Monitored

| Metric | Source | Dashboard |
|--------|--------|-----------|
| CPU usage | cAdvisor / kubelet | Kubernetes / Node |
| Memory usage | cAdvisor | Kubernetes / Node |
| Pod health | kube-state-metrics | Kubernetes |
| App availability | `/api/health` endpoint | Application |
| Error rates | Ingress / app logs | Application |
| Network traffic | Node exporter | Node |

## Deployment

```bash
cd monitoring
bash deploy-monitoring.sh
```

Access Grafana:

```bash
kubectl port-forward -n monitoring svc/grafana 3001:3000
# http://localhost:3001 — admin / changeme-in-production
```

## Alert Rules

Configured in `monitoring/prometheus/alerts.yaml`:

| Alert | Condition | Severity |
|-------|-----------|----------|
| FixWheelPodDown | Pod not Running > 2m | critical |
| HighCPUUsage | CPU > 80% for 5m | warning |
| HighMemoryUsage | Memory > 85% of limit | warning |

## Dashboard Screenshots Checklist

Capture for lab submission:

- [ ] Grafana Kubernetes cluster overview
- [ ] Node CPU / memory dashboard
- [ ] FixWheel pod status panel
- [ ] Prometheus targets page (all UP)
- [ ] Alert rules in Prometheus UI

## Logging with Loki

Loki is deployed for log aggregation. To ship pod logs, install Promtail or use Grafana Agent (optional extension).

Query example in Grafana Explore:

```logql
{namespace="fixwheel"} |= "error"
```

## Demo Script

1. Deploy monitoring stack
2. Generate load: `kubectl run -it loadgen --image=busybox --restart=Never -- wget -q -O- fixwheel-web.fixwheel.svc`
3. Show CPU graph rising in Grafana
4. Scale deployment: `kubectl scale deployment fixwheel-web -n fixwheel --replicas=4`
5. Show HPA and pod count in Grafana / `kubectl get hpa -n fixwheel`

## Report Template

```
Date: ___________
Cluster: Minikube / AWS EKS / ___________
Pods monitored: ___
Alerts firing: ___
Mean response time (/api/health): ___ ms
Uptime during test period: ___%
Notes: ___________
```
