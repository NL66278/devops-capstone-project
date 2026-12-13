.PHONY: all help install venv run

# Load the local .env file (if present) so DATABASE_URI and PORT are
# available to every make target, e.g. `make tests` and `make run`
-include .env
export

help: ## Display this help
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-\\.]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

all: help

.PHONY: cluster
cluster: ## Create a Kubernetes cluster
	$(info Creating Kubernetes cluster with a registry...)
	k3d cluster create --registry-create cluster-registry:0.0.0.0:32000 --port '8080:80@loadbalancer'

.PHONY: tekton
tekton: ## Install Tekton into cluster
	$(info Installing Tekton in the Cluster...)
	kubectl apply --filename https://storage.googleapis.com/tekton-releases/pipeline/latest/release.yaml
	kubectl apply --filename https://storage.googleapis.com/tekton-releases/triggers/latest/release.yaml
	kubectl apply --filename https://storage.googleapis.com/tekton-releases/triggers/latest/interceptors.yaml
	kubectl apply --filename https://storage.googleapis.com/tekton-releases/dashboard/latest/tekton-dashboard-release.yaml

.PHONY: clustertasks
clustertasks: ## Create Tekton Cluster Tasks
	$(info Creating Tekton Cluster Tasks...)
	wget -qO - https://raw.githubusercontent.com/tektoncd/catalog/main/task/openshift-client/0.2/openshift-client.yaml | sed 's/kind: Task/kind: ClusterTask/g' | kubectl create -f -
	wget -qO - https://raw.githubusercontent.com/tektoncd/catalog/main/task/buildah/0.4/buildah.yaml | sed 's/kind: Task/kind: ClusterTask/g' | kubectl create -f -

.PHONY: build
build: ## Build a Docker image
	$(info Building Docker image...)
	docker build --rm --pull --tag accounts:1.0 . 

.PHONY: push
push: ## Push image to K3d registry
	$(info Pushing Docker image to K3D registry...)
	docker tag accounts:1.0 localhost:32000/accounts:1.0
	docker push localhost:32000/accounts:1.0

venv: ## Create a Python 3.13 virtual environment
	$(info Creating Python 3.13 virtual environment...)
	python3.13 -m venv ~/venv

# Postgres image for `make db`: postgres:18-alpine when available (cached locally
# or in the registry), otherwise the original postgres:alpine
POSTGRES_IMAGE = $(shell if docker image inspect postgres:18-alpine >/dev/null 2>&1 || docker manifest inspect postgres:18-alpine >/dev/null 2>&1; then echo postgres:18-alpine; else echo postgres:alpine; fi)

.PHONY: db
db: ## Start the lab Postgres in Docker on host port 5433 (named postgresql when that name is free, e.g. in the course env, so `docker run --link postgresql` works)
	$(info Starting Postgres for the capstone lab in a Docker container, image $(POSTGRES_IMAGE), host port 5433...)
	if docker start postgresql 2>/dev/null; then if ! docker port postgresql 5432/tcp 2>/dev/null | grep -q ':5433'; then docker start devops-capstone-postgres 2>/dev/null || docker run --name devops-capstone-postgres -e POSTGRES_PASSWORD=postgres -p 5433:5432 -d $(POSTGRES_IMAGE); fi; else docker run --name postgresql -e POSTGRES_PASSWORD=postgres -p 5433:5432 -d $(POSTGRES_IMAGE); fi

install: ## Install Python dependencies
	$(info Installing dependencies...)
	python3 -m pip install --upgrade pip wheel
	pip install -r requirements.txt

lint: ## Run the linter
	$(info Running linting...)
	flake8 . --count --select=E9,F63,F7,F82 --show-source --statistics
	flake8 . --count --max-complexity=10 --max-line-length=127 --statistics

.PHONY: tests
tests: ## Run the unit tests
	$(info Running tests...)
	nosetests -vv --with-spec --spec-color --with-coverage --cover-package=service

run: ## Run the service
	$(info Starting service...)
	honcho start
