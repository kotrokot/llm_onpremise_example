sudo docker compose exec -T postgres pg_dump -U litellm litellm > ~/migration-backup/litellm.sql

curl -sfL https://get.k3s.io | sh -

sudo kubectl get nodes

sudo kubectl get pods -A

sudo kubectl create namespace llm

# create secretes
sudo kubectl create secret generic llm-secrets \
  --namespace llm \
  --from-literal=postgres-password='***'

# create postgres storage
sudo kubectl apply -f k8s/postgres-pvc.yaml

# create postgres
sudo kubectl apply -f k8s/postgres.yaml

# restore database
cat ~/migration-backup/litellm.sql | sudo kubectl exec -i deployment/postgres -n llm -- \
  psql -U litellm -d litellm

# create ollama storage
sudo kubectl apply -f k8s/ollama-pvc.yaml

# create ollama
sudo kubectl apply -f k8s/ollama.yaml

# copy ollama data
sudo docker compose exec -T ollama tar -C /root/.ollama -cf - . | \
sudo kubectl exec -i -n llm deployment/ollama -- \
tar -C /root/.ollama -xf -

# add secrets
sudo kubectl patch secret llm-secrets -n llm --type=merge \
  -p '{"stringData":{"master-key":"***","salt-key":"***"}}'

# create configmap for LiteLLM
sudo kubectl create configmap litellm-config \
  -n llm \
  --from-file=config.yaml=litellm/config.yaml

# create litellm
sudo kubectl apply -f k8s/litellm.yaml

# add secrets
sudo kubectl patch secret llm-secrets -n llm --type=merge \
  -p '{"stringData":{"openwebui-api-key":"***","webui-secret-key":"***"}}'

# create open-webui storage
sudo kubectl apply -f k8s/open-webui-pvc.yaml

# create open-webui
sudo kubectl apply -f k8s/open-webui.yaml

#copy data through temporary pod
sudo kubectl apply -f k8s/open-webui-migration.yaml
sudo docker compose exec -T open-webui tar -C /app/backend/data -cf - . | \
sudo kubectl exec -i -n llm open-webui-migration -- tar -C /data -xf -
sudo kubectl delete pod open-webui-migration -n llm
sudo kubectl scale deployment open-webui -n llm --replicas=1

# create ssl secrets
sudo kubectl create secret tls llm-tls \
  -n llm \
  --cert=/etc/letsencrypt/live/api.saippuakivikauppias.com/fullchain.pem \
  --key=/etc/letsencrypt/live/api.saippuakivikauppias.com/privkey.pem

# create ingress
sudo kubectl apply -f k8s/ingress.yaml

# stop docker 
sudo docker compose down
# delete volumes
sudo docker volume rm \
  llm_onpremise_example_ollama_data \
  llm_onpremise_example_open_webui_data \
  llm_onpremise_example_postgres_data