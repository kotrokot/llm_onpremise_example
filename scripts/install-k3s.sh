sudo docker compose exec -T postgres pg_dump -U litellm litellm > ~/migration-backup/litellm.sql

curl -sfL https://get.k3s.io | sh -

sudo kubectl get nodes

sudo kubectl get pods -A

sudo kubectl create namespace llm