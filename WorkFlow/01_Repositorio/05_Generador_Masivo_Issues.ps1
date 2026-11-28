# 05_Generador_Masivo_Issues.ps1 - SABIAPP SPRINT 1
# -------------------------------------------------------------------------
# Generates the 12 technical tasks for SabiApp Sprint 1 (in English)
# and links them automatically to GitHub Project #1 of the repository.
# Dual execution support: GitHub CLI (gh) and GitHub REST/GraphQL API fallback.
# -------------------------------------------------------------------------

param(
    [string]$Token
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$CoreLoader = Join-Path $ScriptDir "..\00_Core_Loader.ps1"

if (Test-Path $CoreLoader) {
    . $CoreLoader
} else {
    $ConfigPath = Join-Path $ScriptDir "..\workflow_config.json"
    if (Test-Path $ConfigPath) {
        $Global:WFConfig = Get-Content $ConfigPath -Raw | ConvertFrom-Json
        $Global:REPO_OWNER  = $WFConfig.project.owner
        $Global:REPO_NAME   = $WFConfig.project.repo_name
        $Global:PROJECT_NUM = $WFConfig.github_settings.project_number
    }
}

$repoOwner  = if ($Global:REPO_OWNER) { $Global:REPO_OWNER } else { "irenepm777" }
$repoName   = if ($Global:REPO_NAME) { $Global:REPO_NAME } else { "PROYECTO-INTERMODULAR" }
$projectNum = if ($Global:PROJECT_NUM) { $Global:PROJECT_NUM } else { 1 }
$repoSlug   = "$repoOwner/$repoName"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "   SABIAPP - SPRINT 1 ISSUES GENERATOR (EP-01)             " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Target Repository: $repoSlug" -ForegroundColor DarkGray
Write-Host "GitHub Project: #$projectNum (Owner: $repoOwner)" -ForegroundColor DarkGray

# -------------------------------------------------------------------------
# Connection Mode Detection (gh CLI vs API Token)
# -------------------------------------------------------------------------
$useCli = $false
$ghCmd = Get-Command gh -ErrorAction SilentlyContinue

if ($ghCmd) {
    $authCheck = gh auth status 2>&1
    if ($LASTEXITCODE -eq 0) {
        $useCli = $true
        Write-Host "[OK] GitHub CLI ('gh') detected and authenticated." -ForegroundColor Green
    }
}

$token = if ($Token) { $Token } else { $null }
if (-not $useCli) {
    if ($token) {
        Write-Host "[INFO] Using Token passed via command line argument." -ForegroundColor Green
    } elseif ($env:GITHUB_TOKEN) {
        $token = $env:GITHUB_TOKEN
        Write-Host "[INFO] Using GITHUB_TOKEN from environment variable." -ForegroundColor Green
    } elseif ($env:GH_TOKEN) {
        $token = $env:GH_TOKEN
        Write-Host "[INFO] Using GH_TOKEN from environment variable." -ForegroundColor Green
    } else {
        Write-Host "`n[!] GitHub CLI is not installed or authenticated." -ForegroundColor Yellow
        Write-Host "    Please provide a GitHub Personal Access Token (PAT) with 'repo' and 'project' scopes." -ForegroundColor Yellow
        $tokenInput = Read-Host "GitHub Personal Access Token (or press ENTER to cancel)"
        if ([string]::IsNullOrWhiteSpace($tokenInput)) {
            Write-Host "[CANCELLED] No token or GitHub CLI provided. Operation aborted." -ForegroundColor Red
            return
        }
        $token = $tokenInput.Trim()
    }
}

# -------------------------------------------------------------------------
# Definition of the 12 Technical Tasks for Sprint 1 (in English)
# -------------------------------------------------------------------------
$issues = @(
    @{
        id          = "T01"
        title       = "[SP1-T01] Create initial class diagram for User, Role and System"
        hu          = "US-35"
        responsable = "Irene Pascual (Backend & Database)"
        estimacion  = "2 h"
        labels      = @("documentation", "backend")
        body        = @"
## 🎯 Objective
Design and document the initial static class diagram modeling `User`, `Role`, `Migration`, and `System` entities, establishing the architectural foundation for the relational database schema in MySQL.

## 📋 Linked User Story
- **US-35:** As a developer, I want a versioned MySQL database, to create and reproduce initial seed data.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Irene Pascual
- **Estimated Effort:** 2 hours
- **Priority:** High (Prerequisite for migrations and schema setup)

## ✅ Technical Acceptance Criteria
- [ ] `User`, `Role`, `Migration`, and `System` entities modeled with primary attributes and field types.
- [ ] Correct domain cardinalities: `User` * -- 1 `Role` and `System` 1 -- * `Migration`.
- [ ] Diagram versioned in standard Mermaid syntax within project technical documentation (`docs/4.12-Plan-Ejecucion-Sprint-1.md`).

## 📦 Definition of Done (DoD)
- [ ] Class diagram reviewed and approved via Pull Request targeting `dev`.
- [ ] Structural consistency verified against upcoming database migration definitions.
"@
    },
    @{
        id          = "T02"
        title       = "[SP1-T02] Create sequence diagram for startup and MySQL access flow"
        hu          = "US-34, US-35"
        responsable = "Irene Pascual / Bakunin Sosa"
        estimacion  = "2 h"
        labels      = @("documentation", "devops", "backend")
        body        = @"
## 🎯 Objective
Model the dynamic startup sequence and communication flow between Docker containers, Nginx reverse proxy, React Frontend, Laravel API, and MySQL database, including the system health check (`GET /api/status`).

## 📋 Linked User Stories
- **US-34:** Reproducible Docker Compose environment.
- **US-35:** Versioned MySQL schema.

## 👤 Assignee & Effort Estimation
- **Planned Assignees:** Irene Pascual / Bakunin Sosa
- **Estimated Effort:** 2 hours
- **Priority:** High

## ✅ Technical Acceptance Criteria
- [ ] Full initialization sequence documented: `docker compose up` -> MySQL container -> Laravel API -> Nginx reverse proxy -> React Frontend.
- [ ] Health check probe `GET /api/status` reflected returning `200 OK`.
- [ ] Sequence diagram versioned in Mermaid syntax within `docs/`.

## 📦 Definition of Done (DoD)
- [ ] Joint technical review completed by Backend and DevOps team members.
- [ ] Approved and merged via Pull Request into `dev`.
"@
    },
    @{
        id          = "T03"
        title       = "[SP1-T03] Configure Docker Compose for frontend, backend and database"
        hu          = "US-34"
        responsable = "Bakunin Sosa (DevOps)"
        estimacion  = "6 h"
        labels      = @("devops", "critical")
        body        = @"
## 🎯 Objective
Orchestrate the containerized local development environment using Docker Compose to ensure Frontend (React/Vite), Backend (Laravel/PHP 8), and Database (MySQL 8.0) run identically across all 3 developers' workstations.

## 📋 Linked User Story
- **US-34:** As a developer, I want to run the project with Docker Compose, to obtain the same environment across all machines.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Bakunin Sosa
- **Estimated Effort:** 6 hours
- **Priority:** Critical (Foundational technical baseline)

## ✅ Technical Acceptance Criteria
- [ ] `docker compose up` starts all three services without errors or host port collisions.
- [ ] Shared internal Docker bridge network for inter-container communication and persistent volume for MySQL data.
- [ ] Comprehensive `.env.example` template provided; zero real credentials committed to repository.
- [ ] Tested and verified across Irene, Bakunin, and Juan Manuel's local machines.

## 📦 Definition of Done (DoD)
- [ ] Clean container startup logs without critical errors or warnings.
- [ ] PR approved by another team member following local environment validation.
"@
    },
    @{
        id          = "T04"
        title       = "[SP1-T04] Set up Nginx reverse proxy, local certificates and HTTPS rules"
        hu          = "US-37"
        responsable = "Bakunin Sosa (DevOps)"
        estimacion  = "4 h"
        labels      = @("devops", "critical")
        body        = @"
## 🎯 Objective
Configure Nginx web server as an internal reverse proxy with SSL/TLS support, secure local certificates, and mandatory HTTP-to-HTTPS redirection rules.

## 📋 Linked User Story
- **US-37:** As a technical team, I want to publish the environment with HTTPS, to validate the application securely.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Bakunin Sosa
- **Estimated Effort:** 4 hours
- **Priority:** High

## ✅ Technical Acceptance Criteria
- [ ] Nginx configured as reverse proxy routing web requests to Frontend and `/api` to Laravel Backend.
- [ ] Port 80 plain HTTP traffic redirects with `301 Moved Permanently` to port 443 HTTPS.
- [ ] Local SSL certificates generated without committing private keys (`.key`) to Git.
- [ ] HTTPS browsing verified without browser connection security blocks.

## 📦 Definition of Done (DoD)
- [ ] HTTP response headers validated using `curl -I` confirming 301 redirection and 200 OK status.
- [ ] Clean `.conf` modular configuration placed within Docker tree.
"@
    },
    @{
        id          = "T05"
        title       = "[SP1-T05] Add database migrations and initial mock seed data"
        hu          = "US-35"
        responsable = "Irene Pascual (Backend & Database)"
        estimacion  = "5 h"
        labels      = @("backend")
        body        = @"
## 🎯 Objective
Implement the relational database schema in MySQL using Laravel migrations and populate tables with 100% synthetic demonstration seed data for roles and test accounts.

## 📋 Linked User Story
- **US-35:** As a developer, I want a versioned MySQL database, to create and reproduce initial seed data.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Irene Pascual
- **Estimated Effort:** 5 hours
- **Priority:** High

## ✅ Technical Acceptance Criteria
- [ ] `php artisan migrate:fresh --seed` rebuilds the entire schema cleanly from scratch.
- [ ] Created tables: `roles`, `users`, `migrations` with required tracking fields.
- [ ] Seeders configure base roles (`admin`, `senior`, `tutor`) and mock demo accounts.
- [ ] Consistency with class diagram T01; strictly zero real personal information used.

## 📦 Definition of Done (DoD)
- [ ] Referential integrity and foreign key constraints verified in MySQL.
- [ ] Pull Request with migration and seeder code tested and approved.
"@
    },
    @{
        id          = "T06"
        title       = "[SP1-T06] Implement health status endpoint and verify frontend connectivity"
        hu          = "US-34, US-35"
        responsable = "Irene Pascual (Backend)"
        estimacion  = "3 h"
        labels      = @("backend", "frontend")
        body        = @"
## 🎯 Objective
Implement a lightweight health check endpoint (`GET /api/status`) in Laravel verifying MySQL database connectivity and validating end-to-end communication from the React frontend.

## 📋 Linked User Stories
- **US-34:** Integrated Docker Compose environment.
- **US-35:** Operational MySQL schema.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Irene Pascual
- **Estimated Effort:** 3 hours
- **Priority:** Medium

## ✅ Technical Acceptance Criteria
- [ ] `GET /api/status` endpoint returns structured JSON confirming API health and active database connection.
- [ ] Graceful error handling: returns degraded status without exposing server stack traces if database is unreachable.
- [ ] Fetch/axios call from React frontend receives `200 OK` response through Nginx reverse proxy.
- [ ] Proper CORS headers configured for local development.

## 📦 Definition of Done (DoD)
- [ ] Integration test documented with curl / HTTP client response screenshot.
- [ ] Code merged into `dev` via approved Pull Request.
"@
    },
    @{
        id          = "T07"
        title       = "[SP1-T07] Build responsive React landing page"
        hu          = "US-36"
        responsable = "Juan Manuel Francisco (Frontend & UX)"
        estimacion  = "6 h"
        labels      = @("frontend", "ui/ux")
        body        = @"
## 🎯 Objective
Develop the initial welcome landing page for SabiApp using React and Tailwind CSS, presenting a clear, engaging value proposition tailored to both senior users and family tutors.

## 📋 Linked User Story
- **US-36:** As a visitor, I want to view an initial landing page, to understand what SabiApp offers.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Juan Manuel Francisco
- **Estimated Effort:** 6 hours
- **Priority:** High

## ✅ Technical Acceptance Criteria
- [ ] Clear value presentation: risk-free administrative sandbox simulators and anti-scam interactive workshop.
- [ ] 100% responsive layout adapting smoothly from 320 px mobile screens to desktop displays.
- [ ] Clear call-to-action buttons navigating toward primary platform modules.
- [ ] Meaningful alternative text (`alt`) on all images and visual icons.

## 📦 Definition of Done (DoD)
- [ ] Zero warnings or errors in browser JavaScript console.
- [ ] Render verified inside Frontend Docker container.
- [ ] PR approved following visual peer review by team.
"@
    },
    @{
        id          = "T08"
        title       = "[SP1-T08] Apply accessible senior typography, contrast and keyboard navigation"
        hu          = "US-36"
        responsable = "Juan Manuel Francisco (Frontend & UX)"
        estimacion  = "4 h"
        labels      = @("frontend", "ui/ux")
        body        = @"
## 🎯 Objective
Enforce WCAG 2.2 AA senior-friendly accessibility standards on the landing page: typographic legibility, high contrast ratios, and full keyboard navigation.

## 📋 Linked User Story
- **US-36:** Accessible and understandable initial landing page.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Juan Manuel Francisco
- **Estimated Effort:** 4 hours
- **Priority:** High

## ✅ Technical Acceptance Criteria
- [ ] *Lexend* font configured as primary typeface with base font size ≥ 18 px for maximum legibility.
- [ ] Text-to-background contrast ratio ≥ 4.5:1 verified across all components.
- [ ] Interactive touch targets and buttons sized at least 48 × 48 px.
- [ ] Full keyboard navigation (Tab, Shift+Tab, Enter) with distinct focus ring (`focus-visible`).
- [ ] Verified usability under 200% browser zoom without layout breakage.

## 📦 Definition of Done (DoD)
- [ ] Automated accessibility audit with WAVE / axe showing 0 critical errors.
- [ ] Manual keyboard accessibility test recorded in `docs/`.
"@
    },
    @{
        id          = "T09"
        title       = "[SP1-T09] Configure cloud VPS, domain DNS and initial HTTPS deployment"
        hu          = "US-37"
        responsable = "Bakunin Sosa (DevOps)"
        estimacion  = "5 h"
        labels      = @("devops")
        body        = @"
## 🎯 Objective
Set up cloud VPS hosting in an energy-efficient European data center, bind official project domain (`.es`), secure operating system, and deploy initial containerized SabiApp stack under HTTPS.

## 📋 Linked User Story
- **US-37:** As a technical team, I want to publish the environment with HTTPS, to validate the application securely.

## 👤 Assignee & Effort Estimation
- **Planned Assignee:** Bakunin Sosa
- **Estimated Effort:** 5 hours
- **Priority:** Medium-High

## ✅ Technical Acceptance Criteria
- [ ] VPS secured: UFW firewall active (ports 22, 80, 443) and SSH key-based authentication.
- [ ] Domain configured with DNS A records resolving to VPS public IP.
- [ ] Valid SSL/TLS certificate (Let's Encrypt / Certbot) with automated renewal cron configured.
- [ ] Landing page and status endpoint publicly reachable over encrypted connection.

## 📦 Definition of Done (DoD)
- [ ] External verification showing HTTPS 200 OK via curl and SSL certificate validation.
- [ ] Deployment steps and environment variables documented in DevOps log.
"@
    },
    @{
        id          = "T10"
        title       = "[SP1-T10] Automate MySQL database backup and verify restore procedure"
        hu          = "US-38"
        responsable = "Bakunin Sosa / Irene Pascual"
        estimacion  = "3 h"
        labels      = @("devops", "backend")
        body        = @"
## 🎯 Objective
Automate database backup generation using `mysqldump` and document/verify the restoration procedure to safeguard against data loss during development.

## 📋 Linked User Story
- **US-38:** As a technical team, I want tested backup and restore procedures, to prevent data loss during development.

## 👤 Assignee & Effort Estimation
- **Planned Assignees:** Bakunin Sosa / Irene Pascual
- **Estimated Effort:** 3 hours
- **Priority:** Medium

## ✅ Technical Acceptance Criteria
- [ ] Automated backup script creating timestamped `.sql.gz` dump outside Docker container.
- [ ] Consistent backup naming convention: `backup_YYYYMMDD_HHMMSS.sql.gz`.
- [ ] Clean container restoration test performed successfully, verifying all tables and seed records.
- [ ] Zero sensitive or personal data exposed in dump files.

## 📦 Definition of Done (DoD)
- [ ] Script versioned in DevOps / WorkFlow directory.
- [ ] Documented evidence of full backup -> delete -> restore cycle saved in `docs/`.
"@
    },
    @{
        id          = "T11"
        title       = "[SP1-T11] Set up branch protection rules and Pull Request template"
        hu          = "All"
        responsable = "Team (Bakunin / Irene / Juan Manuel)"
        estimacion  = "2 h"
        labels      = @("devops", "documentation")
        body        = @"
## 🎯 Objective
Establish repository governance policies: strict protection on `main` and `dev` branches, GitFlow short-lived feature branch workflow, and standardized Pull Request template.

## 📋 Linked User Stories
- Cross-cutting across Sprint 1 and project technical foundation.

## 👤 Assignee & Effort Estimation
- **Planned Assignees:** Team (Bakunin / Irene / Juan Manuel)
- **Estimated Effort:** 2 hours
- **Priority:** High (Repository governance)

## ✅ Technical Acceptance Criteria
- [ ] `main` and `dev` branches protected in GitHub (direct push disabled).
- [ ] At least 1 peer approval required before merging Pull Requests.
- [ ] `.github/pull_request_template.md` created with acceptance criteria and DoD checklist.
- [ ] Branch naming convention (`feature/SP1-Txx-name`) documented in README.

## 📦 Definition of Done (DoD)
- [ ] Test PR created and merged following the complete governance workflow.
- [ ] Approved by unanimous agreement among team members.
"@
    },
    @{
        id          = "T12"
        title       = "[SP1-T12] Perform end-to-end smoke testing, code review and docs update"
        hu          = "All"
        responsable = "Team (Bakunin / Irene / Juan Manuel)"
        estimacion  = "4 h"
        labels      = @("documentation", "critical")
        body        = @"
## 🎯 Objective
Execute the Sprint 1 integration and final review: cross-workstation verification, code quality & linter audit, preventive security review, and documentation finalization for the sprint demo.

## 📋 Linked User Stories
- Global integration of US-34, US-35, US-36, US-37 and US-38.

## 👤 Assignee & Effort Estimation
- **Planned Assignees:** Team (Bakunin / Irene / Juan Manuel)
- **Estimated Effort:** 4 hours
- **Priority:** Critical (Sprint 1 closure)

## ✅ Technical Acceptance Criteria
- [ ] All 3 developers successfully run full pipeline: clone -> `docker compose up` -> landing -> API endpoint -> MySQL.
- [ ] Linter clean, formatting consistent, and zero secrets committed to Git history.
- [ ] Sprint 1 plan (`docs/4.12-Plan-Ejecucion-Sprint-1.md`) and project README updated to reflect real state.
- [ ] Sprint review log completed and ready for increment presentation.

## 📦 Definition of Done (DoD)
- [ ] Tasks T01 through T11 marked Done on Kanban board.
- [ ] Working sprint increment prepared for instructor / evaluator demo.
"@
    }
)

# -------------------------------------------------------------------------
# Creation and Linking Functions
# -------------------------------------------------------------------------

function Create-Issue-With-Cli {
    param($issue)
    $labelArg = ($issue.labels -join ",")
    Write-Host "  -> Creating via 'gh': $($issue.title)..." -ForegroundColor Yellow
    $issueUrl = gh issue create --repo $repoSlug --title $issue.title --body $issue.body --label $labelArg 2>&1
    if ($LASTEXITCODE -eq 0 -and $issueUrl -match "https://github.com/") {
        Write-Host "     [OK] Issue created: $issueUrl" -ForegroundColor Green
        Write-Host "     -> Linking to Project #$projectNum..." -ForegroundColor DarkGray
        $linkOut = gh project item-add $projectNum --owner $repoOwner --url $issueUrl 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "     [OK] Linked to Project #$projectNum." -ForegroundColor Green
        } else {
            Write-Host "     [WARNING] Could not auto-link to project: $linkOut" -ForegroundColor DarkYellow
        }
        return $true
    } else {
        Write-Host "     [ERROR] Failed to create issue: $issueUrl" -ForegroundColor Red
        return $false
    }
}

function Create-Issue-With-Api {
    param($issue, $authToken)
    Write-Host "  -> Creating via REST API: $($issue.title)..." -ForegroundColor Yellow
    
    $headers = @{
        "Authorization"        = "Bearer $authToken"
        "Accept"               = "application/vnd.github+json"
        "X-GitHub-Api-Version" = "2022-11-28"
        "User-Agent"           = "SabiApp-WorkFlow-Script"
    }
    
    $payload = @{
        title  = $issue.title
        body   = $issue.body
        labels = $issue.labels
    } | ConvertTo-Json -Depth 5
    
    try {
        $uri = "https://api.github.com/repos/$repoSlug/issues"
        $res = Invoke-RestMethod -Uri $uri -Method Post -Headers $headers -Body $payload -ContentType "application/json; charset=utf-8"
        $issueUrl = $res.html_url
        $nodeId = $res.node_id
        Write-Host "     [OK] Issue created: $issueUrl" -ForegroundColor Green
        
        Link-Issue-Project-GraphQL -contentId $nodeId -authToken $authToken
        return $true
    } catch {
        Write-Host "     [ERROR] API REST Error: $_" -ForegroundColor Red
        return $false
    }
}

function Link-Issue-Project-GraphQL {
    param($contentId, $authToken)
    try {
        $headers = @{
            "Authorization" = "Bearer $authToken"
            "Accept"        = "application/vnd.github+json"
            "User-Agent"    = "SabiApp-WorkFlow-Script"
        }
        
        $queryPayload = @{
            query = "query { user(login: ""$repoOwner"") { projectV2(number: $projectNum) { id } } }"
        } | ConvertTo-Json
        $projRes = Invoke-RestMethod -Uri "https://api.github.com/graphql" -Method Post -Headers $headers -Body $queryPayload -ContentType "application/json"
        $projectId = $projRes.data.user.projectV2.id
        
        if ($projectId) {
            $mutationPayload = @{
                query = ('mutation { addProjectV2ItemById(input: {projectId: "' + $projectId + '", contentId: "' + $contentId + '"}) { item { id } } }')
            } | ConvertTo-Json
            $mutRes = Invoke-RestMethod -Uri "https://api.github.com/graphql" -Method Post -Headers $headers -Body $mutationPayload -ContentType "application/json"
            if ($mutRes.data.addProjectV2ItemById.item.id) {
                Write-Host "     [OK] Linked to Project #$projectNum via GraphQL." -ForegroundColor Green
            }
        }
    } catch {
        Write-Host "     [INFO] GraphQL project linking note: $($_.Exception.Message)" -ForegroundColor DarkGray
    }
}

# -------------------------------------------------------------------------
# Execution Loop
# -------------------------------------------------------------------------
$createdCount = 0
$totalIssues = $issues.Count

Write-Host "`nStarting creation of $totalIssues Sprint 1 Issues..." -ForegroundColor Cyan

foreach ($item in $issues) {
    $ok = $false
    if ($useCli) {
        $ok = Create-Issue-With-Cli -issue $item
    } else {
        $ok = Create-Issue-With-Api -issue $item -authToken $token
    }
    
    if ($ok) { $createdCount++ }
    Start-Sleep -Milliseconds 400
}

Write-Host "`n==========================================================" -ForegroundColor Cyan
Write-Host " Summary: [$createdCount / $totalIssues] Issues processed successfully." -ForegroundColor Green
Write-Host " Project Kanban Board: https://github.com/users/$repoOwner/projects/$projectNum" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
