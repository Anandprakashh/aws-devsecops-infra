ENV        ?= dev
ENV_DIR    := envs/$(ENV)
export AWS_DEFAULT_REGION ?= eu-west-2

.PHONY: init plan apply destroy fmt fmt-check validate lint docs ci \
        floci-start floci-stop floci-env clean

init: ; cd $(ENV_DIR) && terraform init

plan: ; cd $(ENV_DIR) && terraform plan -input=false

apply: ; cd $(ENV_DIR) && terraform apply

destroy: ; cd $(ENV_DIR) && terraform destroy

fmt: ; terraform fmt -recursive

fmt-check: ; terraform fmt -check -recursive -diff

validate: ; cd $(ENV_DIR) && terraform init -backend=false && terraform validate

lint: ; tflint --init && tflint --recursive

docs:
    @for m in modules/*/; do \
        echo "docs: $$m"; terraform-docs markdown-table $$m > $$m/README.md || true; \
    done

# Everything CI runs, locally:
ci: fmt-check lint validate plan

# --- Floci (£0 local AWS emulator) ---
floci-start: ; floci start
floci-stop: ; floci stop
floci-env:
    @echo 'export AWS_ACCESS_KEY_ID=test'
    @echo 'export AWS_SECRET_ACCESS_KEY=test'
    @echo 'export AWS_ENDPOINT_URL=http://localhost:4566'
    @echo 'export AWS_REGION=eu-west-2'

clean: ; find . -type d -name ".terraform" -exec rm -rf {} + ; find . -name ".terraform.lock.hcl" -prune -false -o -name "tfplan" -exec rm -f {} +