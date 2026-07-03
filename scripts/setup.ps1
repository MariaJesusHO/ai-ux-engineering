# Installs the UX Engineering Flow framework into a target React/TypeScript repo.
# Usage: pwsh scripts/setup.ps1 -TargetRepo C:\path\to\target-repo

param(
  [Parameter(Mandatory = $true)]
  [string]$TargetRepo
)

$SourceDir = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path $TargetRepo)) {
  Write-Error "Target directory does not exist: $TargetRepo"
  exit 1
}

Write-Host "Installing UX Engineering Flow into: $TargetRepo"
Write-Host ""

# Create directories
New-Item -ItemType Directory -Force "$TargetRepo\.agent" | Out-Null
New-Item -ItemType Directory -Force "$TargetRepo\.claude" | Out-Null
New-Item -ItemType Directory -Force "$TargetRepo\.github\workflows" | Out-Null
New-Item -ItemType Directory -Force "$TargetRepo\docs" | Out-Null

# Copy files
Copy-Item "$SourceDir\.agent\ux-engineering-flow.md"    "$TargetRepo\.agent\ux-engineering-flow.md" -Force
Copy-Item "$SourceDir\.agent\component-inventory.json"  "$TargetRepo\.agent\component-inventory.json" -Force
Copy-Item "$SourceDir\.github\pull_request_template.md" "$TargetRepo\.github\pull_request_template.md" -Force
Copy-Item "$SourceDir\templates\github\ux-engineering-qa.yml" "$TargetRepo\.github\workflows\ux-engineering-qa.yml" -Force

if (-not (Test-Path "$TargetRepo\docs\component-decisions.md")) {
  Copy-Item "$SourceDir\docs\component-decisions.md" "$TargetRepo\docs\component-decisions.md"
  Write-Host "Created docs/component-decisions.md"
} else {
  Write-Host "Skipped docs/component-decisions.md (already exists)"
}

Write-Host ""
Write-Host "Files installed. Now configure .agent/component-inventory.json in your project."
Write-Host ""
Write-Host "  Required fields:"
Write-Host "    designSystem.path        Path to design-system components (blank if none)"
Write-Host "    designSystem.alias       Import alias e.g. @your-org/ui"
Write-Host "    designSystem.tokenPrefix CSS variable prefix e.g. --your-prefix-"
Write-Host ""

$Configure = Read-Host "Configure component-inventory.json now? [y/N]"
if ($Configure -match '^[Yy]$') {
  $DsPath    = Read-Host "  designSystem.path   (e.g. packages/ui/src/components)"
  $DsAlias   = Read-Host "  designSystem.alias  (e.g. @acme/ui)"
  $DsCss     = Read-Host "  designSystem.cssImportPattern  (e.g. @acme/ui/components/{Component}/{Component}.css)"
  $DsPrefix  = Read-Host "  designSystem.tokenPrefix  (e.g. --acme-)"
  $SharedPath   = Read-Host "  shared.path  (default: src/shared/components)"
  $FeaturesPath = Read-Host "  features.path  (default: src/features/*/components)"
  if (-not $SharedPath)   { $SharedPath   = "src/shared/components" }
  if (-not $FeaturesPath) { $FeaturesPath = "src/features/*/components" }

  $configPath = "$TargetRepo\.agent\component-inventory.json"
  $config = Get-Content $configPath -Raw | ConvertFrom-Json
  $config.designSystem.path               = $DsPath
  $config.designSystem.alias              = $DsAlias
  $config.designSystem.cssImportPattern   = $DsCss
  $config.designSystem.tokenPrefix        = $DsPrefix
  $config.shared.path                     = $SharedPath
  $config.features.path                   = $FeaturesPath
  $config | ConvertTo-Json -Depth 10 | Out-File $configPath -Encoding utf8
  Write-Host "component-inventory.json updated."
}

Write-Host ""
Write-Host "Verify package.json has these scripts (required quality gates):"
Write-Host '  "lint": "eslint ."'
Write-Host '  "build": "tsc -b && vite build"   (or your build command)'
Write-Host '  "qa":   "npm run lint && npm run build"'
Write-Host ""
Write-Host "Done. Start a task with:"
Write-Host '  "Run UX Engineering Flow. [your context or idea]"'
