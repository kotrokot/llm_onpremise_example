sudo kubectl create namespace monitoring

sudo kubectl apply -f k8s/monitoring/prometheus-config.yaml

sudo kubectl apply -f k8s/monitoring/exporters.yaml

sudo kubectl apply -f k8s/monitoring/prometheus.yaml