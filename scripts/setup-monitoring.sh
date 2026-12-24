sudo kubectl create namespace monitoring

sudo kubectl apply -f k8s/monitoring/prometheus-config.yaml

sudo kubectl apply -f k8s/monitoring/exporters.yaml

sudo kubectl apply -f k8s/monitoring/prometheus.yaml

sudo kubectl create secret generic grafana-secret -n monitoring --from-literal=admin-password='***'

sudo kubectl apply -f k8s/monitoring/grafana.yaml