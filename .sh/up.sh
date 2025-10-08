gcloud deployment-manager deployments create networking101 --config networking-lab.yaml
gcloud compute firewall-rules create networking-firewall-allow-http \
  --allow tcp:80 --network networking101 --source-ranges 0.0.0.0/0 \
  --target-tags http-server

gcloud compute instance-templates create "us-east1-template" \
  --image-project debian-cloud \
  --image debian-9-stretch-v20200805 \
  --machine-type f1-micro \
  --subnet "us-east1" \
  --metadata "startup-script-url=gs://cs430/networking101/website/startup.sh" \
  --region "us-east1" \
  --tags "http-server"

gcloud compute instance-templates create "europe-west1-template" \
  --image-project debian-cloud \
  --image debian-9-stretch-v20200805 \
  --machine-type f1-micro \
  --subnet "europe-west1" \
  --metadata "startup-script-url=gs://cs430/networking101/website/startup.sh" \
  --region "europe-west1" \
  --tags "http-server"

gcloud compute health-checks create http instance-health-check \
  --check-interval=30s \
  --port=80 \
  --timeout=10s \
  --unhealthy-threshold=3

gcloud compute instance-groups managed create europe-west1-mig \
  --size 3 \
  --region europe-west1 \
  --template europe-west1-template

gcloud compute instance-groups managed update europe-west1-mig \
  --health-check instance-health-check \
  --initial-delay 120 \
  --region europe-west1

gcloud compute instance-groups set-named-ports europe-west1-mig \
  --named-ports=http:80 --region europe-west1

gcloud compute instance-groups managed create us-east1-mig \
  --size 1 \
  --region us-east1 \
  --template us-east1-template

gcloud compute instance-groups managed update us-east1-mig \
  --health-check instance-health-check \
  --initial-delay 120 \
  --region us-east1

gcloud compute instance-groups managed set-autoscaling us-east1-mig \
  --mode on \
  --region us-east1 \
  --min-num-replicas=1 --max-num-replicas=5 \
  --cool-down-period=45 \
  --scale-based-on-load-balancing \
  --target-load-balancing-utilization=0.8

gcloud compute instance-groups set-named-ports us-east1-mig \
  --named-ports=http:80 --region us-east1

gcloud compute backend-services create webserver-backend-migs \
  --protocol=http --port-name=http --timeout=30s \
  --health-checks=instance-health-check \
  --global

gcloud compute backend-services add-backend webserver-backend-migs \
  --instance-group=europe-west1-mig --instance-group-region=europe-west1 \
  --balancing-mode=utilization --max-utilization=0.8 \
  --global

gcloud compute backend-services add-backend webserver-backend-migs \
  --instance-group=us-east1-mig --instance-group-region=us-east1 \
  --balancing-mode=rate --max-rate-per-instance=50 \
  --global

gcloud compute url-maps create webserver-frontend-lb \
  --default-service webserver-backend-migs

gcloud compute target-http-proxies create webserver-proxy \
  --url-map webserver-frontend-lb

gcloud compute addresses create webserver-frontend-ip --ip-version=ipv4 --global

gcloud compute forwarding-rules create webserver-frontend-fwrule \
  --ip-protocol=tcp --ports=80 --address=webserver-frontend-ip \
  --target-http-proxy webserver-proxy \
  --global
