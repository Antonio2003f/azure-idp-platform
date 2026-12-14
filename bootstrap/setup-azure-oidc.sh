#!/usr/bin/env bash
set -euo pipefail


GITHUB_ORG="Antonio2003f"        
GITHUB_REPO="azure-idp-platform"
LOCATION="eastus"
TFSTATE_RG="rg-idp-tfstate-prod"

TFSTATE_SA="stoidptfstate$(openssl rand -hex 3)"
TFSTATE_CONTAINER="tfstate"
APP_NAME="sp-github-actions-azure-idp"

SUBSCRIPTION_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)

echo ">>> 1. Creare Resource Group si Storage Account pentru Terraform State..."
az group create \
  --name "$TFSTATE_RG" \
  --location "$LOCATION" \
  --tags Environment="Platform-Core" ManagedBy="Bootstrap-Script"

az storage account create \
  --name "$TFSTATE_SA" \
  --resource-group "$TFSTATE_RG" \
  --location "$LOCATION" \
  --sku Standard_LRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false

# Activam versioning pe Blob-uri pentru recuperare in caz de corupere a state-ului (Best Practice TA-004)
az storage account blob-service-properties update \
  --account-name "$TFSTATE_SA" \
  --resource-group "$TFSTATE_RG" \
  --enable-versioning true

az storage container create \
  --name "$TFSTATE_CONTAINER" \
  --account-name "$TFSTATE_SA" \
  --auth-mode login

echo ">>> 2. Creare Entra ID App Registration & Service Principal..."
APP_ID=$(az ad app create --display-name "$APP_NAME" --query appId -o tsv)
SP_OBJECT_ID=$(az ad sp create --id "$APP_ID" --query id -o tsv)

# Atribuim rolul Contributor la nivel de Subscriptie (pentru a putea crea RG-uri noi per mediu)
az role assignment create \
  --assignee-object-id "$SP_OBJECT_ID" \
  --assignee-principal-type ServicePrincipal \
  --role "Contributor" \
  --scope "/subscriptions/$SUBSCRIPTION_ID"

# Atribuim rolul Storage Blob Data Contributor pe Storage Account-ul de state
STORAGE_ID=$(az storage account show --name "$TFSTATE_SA" --resource-group "$TFSTATE_RG" --query id -o tsv)
az role assignment create \
  --assignee-object-id "$SP_OBJECT_ID" \
  --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Contributor" \
  --scope "$STORAGE_ID"

echo ">>> 3. Configurare OIDC Federated Credentials pentru GitHub Actions..."
# Credential 1: Rulari pe branch-ul main (apply, destroy)
az ad app federated-credential create \
  --id "$APP_ID" \
  --parameters "{
    \"name\": \"github-main-branch\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"repo:${GITHUB_ORG}/${GITHUB_REPO}:ref:refs/heads/main\",
    \"description\": \"GitHub Actions main branch OIDC\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }"

# Credential 2: Rulari pe Pull Requests (pentru testarea modulelor)
az ad app federated-credential create \
  --id "$APP_ID" \
  --parameters "{
    \"name\": \"github-pull-requests\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"repo:${GITHUB_ORG}/${GITHUB_REPO}:pull_request\",
    \"description\": \"GitHub Actions PR OIDC\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }"

echo "=================================================================="
echo "SETUP COMPLET! Salveaza urmatoarele valori in GitHub Secrets/Vars:"
echo "AZURE_CLIENT_ID:       $APP_ID"
echo "AZURE_TENANT_ID:       $TENANT_ID"
echo "AZURE_SUBSCRIPTION_ID: $SUBSCRIPTION_ID"
echo "TFSTATE_RG:            $TFSTATE_RG"
echo "TFSTATE_SA:            $TFSTATE_SA"
echo "TFSTATE_CONTAINER:     $TFSTATE_CONTAINER"
echo "=================================================================="