param(
  [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
  param([string]$Message)
  $failures.Add($Message) | Out-Null
}

function Require-File {
  param([string]$Path)
  if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
    Add-Failure "Missing file: $Path"
  }
}

$app = Join-Path $Root "auto_ergonomics_assessment.html"
$context = Join-Path $Root "docs\CONTEXT.md"
$agentGuide = Join-Path $Root "AGENTS.md"

Require-File $app
Require-File $context
Require-File $agentGuide

if (Test-Path -LiteralPath $app -PathType Leaf) {
  $html = Get-Content -LiteralPath $app -Raw -Encoding UTF8

  $requiredPatterns = @(
    "<!DOCTYPE html>",
    "<html lang=""ko"">",
    "<canvas id=""canvas""",
    "id=""fileInput""",
    "OWAS",
    "REBA",
    "RULA",
    "Snook",
    "id=""htmlReportBtn""",
    "poseDetection",
    "function evaluateOWAS",
    "function evaluateREBA",
    "function evaluateRULA",
    "function evaluateSnook",
    "function exportHtmlReport"
  )

  foreach ($pattern in $requiredPatterns) {
    if ($html -notlike "*$pattern*") {
      Add-Failure "Missing expected app pattern: $pattern"
    }
  }

  $localRefs = New-Object System.Collections.Generic.HashSet[string]
  foreach ($match in [regex]::Matches($html, '(?:src|href|data-demo)=["'']([^"'']+)["'']')) {
    $ref = $match.Groups[1].Value
    if ($ref -match '^(https?:|data:|#|mailto:|javascript:)' -or [string]::IsNullOrWhiteSpace($ref)) {
      continue
    }
    $null = $localRefs.Add($ref)
  }

  foreach ($ref in $localRefs) {
    $normalized = $ref -replace '/', '\'
    $target = Join-Path $Root $normalized
    if (-not (Test-Path -LiteralPath $target)) {
      Add-Failure "Broken local reference in app: $ref"
    }
  }

  $demoCount = ([regex]::Matches($html, 'data-demo=["'']input_images/')).Count
  if ($demoCount -lt 3) {
    Add-Failure "Expected at least 3 demo image buttons, found $demoCount"
  }
}

$imageDir = Join-Path $Root "input_images"
if (-not (Test-Path -LiteralPath $imageDir -PathType Container)) {
  Add-Failure "Missing input_images directory"
} else {
  $imageCount = @(Get-ChildItem -LiteralPath $imageDir -File -Include *.jpg,*.jpeg,*.png).Count
  if ($imageCount -lt 1) {
    Add-Failure "No input images found"
  }
}

if ($failures.Count -gt 0) {
  Write-Host "Validation failed:" -ForegroundColor Red
  foreach ($failure in $failures) {
    Write-Host " - $failure" -ForegroundColor Red
  }
  exit 1
}

Write-Host "Validation passed: app structure, docs, and local references look good." -ForegroundColor Green
