# FastAPI Azure CI/CD Deployment

A containerized FastAPI application deployed to Microsoft Azure using Terraform, Docker, Azure Container Registry, Azure App Service, and Azure DevOps Pipelines.

## Architecture

```text
GitHub
   |
   v
Azure DevOps Pipeline
   |
   +----------------------+
   |                      |
   v                      v
Terraform              Docker Build
   |                      |
   v                      v
Azure Infrastructure   Azure Container Registry
   |                      |
   |                      v
   |                  Docker Image
   |                      |
   +----------------------+
              |
              v
       Azure App Service
              |
              v
        FastAPI Application
```

## Technologies

* Python / FastAPI
* Docker
* Terraform
* Microsoft Azure
* Azure Container Registry (ACR)
* Azure App Service
* Azure DevOps Pipelines
* Azure Managed Identity
* Azure RBAC

## Project Structure

```text
.
├── app/
│   ├── main.py
│   └── requirements.txt
├── Terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── ...
├── dockerfile
├── azure-pipelines.yml
└── .gitignore
```

## Application

The application is a simple FastAPI service used to demonstrate the deployment pipeline.

Example response:

```json
{
  "message": "Hello from FastAPI - New version"
}
```

## Infrastructure with Terraform

Terraform provisions the Azure infrastructure required to run the application, including:

* Resource Group
* Azure Container Registry
* App Service Plan
* Linux App Service
* System-assigned Managed Identity
* RBAC role assignments

Terraform state is stored remotely in Azure Blob Storage.

### Terraform workflow

```bash
cd Terraform

terraform init
terraform plan
terraform apply
```

## Docker

The FastAPI application is packaged into a Docker image.

Build locally:

```bash
docker build -t myapp .
```

Run locally:

```bash
docker run -p 8000:8000 myapp
```

The application can then be accessed at:

```text
http://localhost:8000
```

## CI/CD Pipeline

The Azure DevOps pipeline is divided into three stages.

### 1. Infrastructure

Terraform:

```text
terraform init
        ↓
terraform plan
        ↓
terraform apply
```

The pipeline provisions and configures the Azure infrastructure.

### 2. Build

The pipeline builds the Docker image and pushes it to Azure Container Registry.

Images are tagged using the Azure DevOps build ID:

```text
myapp:<build-id>
```

### 3. Deploy

The pipeline deploys the newly built container image to Azure App Service.

The image is referenced using:

```text
<acr-login-server>/myapp:<build-id>
```

## Authentication and Security

The deployment uses Azure identities rather than hard-coded credentials.

### Azure DevOps → Azure

The Azure DevOps pipeline uses an Azure Resource Manager service connection with Workload Identity Federation.

This allows the pipeline to authenticate to Azure without storing a client secret.

### App Service → ACR

The App Service uses a System Assigned Managed Identity.

The identity is granted:

```text
AcrPull
```

on the Azure Container Registry.

This allows App Service to pull private container images from ACR without storing registry usernames or passwords.

## Deployment Flow

A change pushed to the `main` branch triggers the Azure DevOps pipeline:

```text
git push
    |
    v
Azure DevOps
    |
    v
Terraform
    |
    +--> Provision/update Azure infrastructure
    |
    v
Docker Build
    |
    v
Push image to ACR
    |
    v
Deploy image to App Service
    |
    v
FastAPI running on Azure
```

## Lessons Learned

This project demonstrates several practical DevOps concepts:

* Infrastructure as Code with Terraform
* Remote Terraform state
* Azure RBAC
* Managed identities
* Workload Identity Federation
* Docker containerization
* Azure Container Registry
* Azure App Service
* CI/CD pipelines
* Terraform outputs between pipeline stages
* Secure container image authentication

The deployment also involved troubleshooting real Azure authorization issues, including RBAC permissions for Terraform, Azure Blob Storage state access, ACR access, and App Service container image pulls.

## Live Application

The deployed application is hosted on Azure App Service.

Repository:

[GitHub](https://github.com/nuelkoya/myapp-terraform-docker-fastapi)
