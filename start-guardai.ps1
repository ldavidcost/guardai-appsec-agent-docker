$secKey = Read-Host "Cole sua GEMINI_API_KEY (entrada oculta)" -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secKey)
try {
    $plainKey = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    if ([string]::IsNullOrWhiteSpace($plainKey)) {
        Write-Warning "Nenhuma chave informada. Execucao cancelada."
        exit 1
    }
    docker compose -f lab/docker/docker-compose.yml run --rm `
        -e GEMINI_API_KEY="$plainKey" `
        -e GOOGLE_API_KEY="$plainKey" `
        guardai_agent
}
finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    Remove-Variable plainKey, secKey, bstr -ErrorAction SilentlyContinue
}
