# Create database secret WITHOUT editing YAML files
# Run: .\kubernetes\create-db-secret.ps1

param(
    [Parameter(Mandatory = $true)]
    [string]$DatabaseUrl,

    [Parameter(Mandatory = $true)]
    [string]$DirectUrl
)

kubectl create namespace fixwheel --dry-run=client -o yaml | kubectl apply -f -

kubectl delete secret fixwheel-db-secret -n fixwheel --ignore-not-found

kubectl create secret generic fixwheel-db-secret `
    --namespace fixwheel `
    --from-literal=DATABASE_URL="$DatabaseUrl" `
    --from-literal=DIRECT_URL="$DirectUrl"

Write-Host "Secret fixwheel-db-secret created in namespace fixwheel" -ForegroundColor Green
