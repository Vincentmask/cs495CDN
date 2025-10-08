gcloud compute forwarding-rules delete webserver-frontend-fwrule --global
gcloud compute target-http-proxies delete webserver-proxy
gcloud compute addresses delete webserver-frontend-ip --global
gcloud compute url-maps delete webserver-frontend-lb
gcloud compute backend-services delete webserver-backend-migs --global
gcloud compute instance-groups managed delete us-east1-mig --region us-east1
gcloud compute instance-groups managed delete europe-west1-mig --region europe-west1
gcloud compute health-checks delete instance-health-check
gcloud compute firewall-rules delete networking-firewall-allow-http
gcloud compute instance-templates delete us-east1-template
gcloud compute instance-templates delete europe-west1-template
gcloud deployment-manager deployments delete networking101
