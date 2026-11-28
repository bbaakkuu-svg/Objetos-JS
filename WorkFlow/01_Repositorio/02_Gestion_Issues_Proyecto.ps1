# 02_Gestion_Issues_Proyecto.ps1 - VINCULACIÓN AL PROYECTO GITHUB
# -------------------------------------------------------------------------
# Sincroniza todas las Tareas abiertas (Issues) con el Tablero #1 de SabiApp en GitHub.
# Soporte dual: GitHub CLI (gh) y fallback por GitHub GraphQL/REST API.
# -------------------------------------------------------------------------

param(
    [string]$Token
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$ConfigPath = Join-Path $ScriptDir "..\workflow_config.json"

if (Test-Path $ConfigPath) {
    $WFConfig   = Get-Content $ConfigPath -Raw | ConvertFrom-Json
    $owner      = $WFConfig.project.owner
    $repoName   = $WFConfig.project.repo_name
    $projectNum = $WFConfig.github_settings.project_number
} else {
    $remote     = (git remote get-url origin) -replace "https://github.com/", "" -replace ".git", ""
    $owner      = $remote.Split("/")[0]
    $repoName   = $remote.Split("/")[1]
    $projectNum = 1
}

$repoSlug = "$owner/$repoName"

Write-Host "`n--- SINCRONIZANDO TAREAS CON PROYECTO GITHUB ---" -ForegroundColor Cyan
Write-Host "Repositorio: $repoSlug" -ForegroundColor DarkGray
Write-Host "Usuario/Owner: $owner | Proyecto: #$projectNum" -ForegroundColor DarkGray

$ghCmd = Get-Command gh -ErrorAction SilentlyContinue
$useCli = $false

if ($ghCmd) {
    $authCheck = gh auth status 2>&1
    if ($LASTEXITCODE -eq 0) {
        $useCli = $true
    }
}

if ($useCli) {
    Write-Host "[OK] Usando GitHub CLI para sincronización..." -ForegroundColor Green
    $urls = gh issue list --repo $repoSlug --state open --limit 60 --json url --jq '.[].url'
    
    if ($null -eq $urls -or $urls.Count -eq 0) {
        Write-Host "[!] No se han encontrado tareas abiertas en $repoSlug." -ForegroundColor Yellow
    } else {
        Write-Host "Se van a vincular $($urls.Count) tareas al Proyecto #$projectNum..." -ForegroundColor Yellow
        foreach ($url in $urls) {
            Write-Host "  -> Vinculando: $url ..." -ForegroundColor White
            gh project item-add $projectNum --owner $owner --url $url
        }
        Write-Host "`n[ÉXITO] ¡Tablero sincronizado y al día!" -ForegroundColor Green
        Write-Host "Revisa tu tablero en: https://github.com/users/$owner/projects/$projectNum" -ForegroundColor Cyan
    }
} else {
    $token = if ($Token) { $Token } else { $null }
    if (-not $token) { $token = $env:GITHUB_TOKEN }
    if (-not $token) { $token = $env:GH_TOKEN }
    if (-not $token) {
        Write-Host "`n[!] GitHub CLI no está disponible. Para usar la API REST, introduce un Token de GitHub." -ForegroundColor Yellow
        $token = (Read-Host "GitHub Token (o ENTER para cancelar)").Trim()
        if ([string]::IsNullOrWhiteSpace($token)) {
            Write-Host "[CANCELADO] Operación detenida." -ForegroundColor Red
            return
        }
    }
    
    Write-Host "[OK] Conectando con GitHub API..." -ForegroundColor Green
    $headers = @{
        "Authorization" = "Bearer $token"
        "Accept"        = "application/vnd.github+json"
        "User-Agent"    = "SabiApp-WorkFlow-Script"
    }
    
    # 1. Obtener ID del proyecto mediante GraphQL
    $queryPayload = @{
        query = "query { user(login: ""$owner"") { projectV2(number: $projectNum) { id } } }"
    } | ConvertTo-Json
    try {
        $resProj = Invoke-RestMethod -Uri "https://api.github.com/graphql" -Method Post -Headers $headers -Body $queryPayload -ContentType "application/json"
        $projectId = $resProj.data.user.projectV2.id
    } catch {
        Write-Host ("[ERROR] No se pudo obtener el proyecto #" + $projectNum + " de " + $owner + ": " + $_) -ForegroundColor Red
        return
    }
    
    # 2. Listar issues abiertas
    $issuesUri = "https://api.github.com/repos/$repoSlug/issues?state=open&per_page=60"
    $openIssues = Invoke-RestMethod -Uri $issuesUri -Method Get -Headers $headers
    
    if ($openIssues.Count -eq 0) {
        Write-Host "[!] No hay tareas abiertas para vincular." -ForegroundColor Yellow
        return
    }
    
    Write-Host "Se encontraron $($openIssues.Count) tareas abiertas. Vinculando..." -ForegroundColor Yellow
    foreach ($iss in $openIssues) {
        # Omitir Pull Requests
        if ($iss.pull_request) { continue }
        
        Write-Host ("  -> Vinculando #" + $iss.number + ": " + $iss.title + "...") -ForegroundColor White
        $cId = $iss.node_id
        $mutationPayload = @{
            query = ('mutation { addProjectV2ItemById(input: {projectId: "' + $projectId + '", contentId: "' + $cId + '"}) { item { id } } }')
        } | ConvertTo-Json
        try {
            $null = Invoke-RestMethod -Uri "https://api.github.com/graphql" -Method Post -Headers $headers -Body $mutationPayload -ContentType "application/json"
            Write-Host "     [OK] Vinculada." -ForegroundColor Green
        } catch {
            Write-Host "     [AVISO] No vinculada: $_" -ForegroundColor DarkGray
        }
    }
    Write-Host "`n[ÉXITO] Proceso completado. Revisa tu tablero en: https://github.com/users/$owner/projects/$projectNum" -ForegroundColor Green
}
