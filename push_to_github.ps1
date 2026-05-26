# push_to_github.ps1
# Script to automate and verify pushing dd-solo repository to GitHub

$ErrorActionPreference = "Stop"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "             GITHUB PUSH & VERIFICATION SCRIPT            " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. REPO_CREATION
Write-Host "[STEP 1] GitHub Repository Creation" -ForegroundColor Yellow
Write-Host "Please ensure you have created a PRIVATE repository named 'dd-solo' on GitHub." -ForegroundColor Gray
Write-Host "Steps to create:" -ForegroundColor Gray
Write-Host " 1. Go to: https://github.com/new" -ForegroundColor Gray
Write-Host " 2. Repository name: dd-solo" -ForegroundColor Gray
Write-Host " 3. Description (optional): D&D Solo RPG Campaign" -ForegroundColor Gray
Write-Host " 4. Visibility: PRIVATE (Crucial to protect configurations)" -ForegroundColor Gray
Write-Host " 5. Leave all initializations (README, .gitignore, license) unchecked." -ForegroundColor Gray
Write-Host " 6. Click 'Create repository'." -ForegroundColor Gray
Write-Host ""

# Locate Git binary
$gitPath = "C:\Program Files\Git\cmd\git.exe"
if (-not (Test-Path $gitPath)) {
    try {
        $gitPath = & "where.exe" git 2>$null | Select-Object -First 1
    } catch {
        $gitPath = "git"
    }
}

# 2. REMOTE ORIGIN COLLISION VERIFICATION
Write-Host "[STEP 2] Verifying Remote Configurations" -ForegroundColor Yellow
$originExists = $false
try {
    $currentRemote = & $gitPath remote get-url origin 2>$null
    if ($currentRemote) {
        $originExists = $true
    }
} catch {}

if ($originExists) {
    Write-Host "[WARNING] Remote origin already exists: $currentRemote" -ForegroundColor Red
    $choice = Read-Host "Do you want to overwrite it? (y/n)"
    if ($choice.ToLower() -ne 'y') {
        Write-Host "Execution aborted by the user." -ForegroundColor Yellow
        exit
    }
    Write-Host "Removing existing remote origin..." -ForegroundColor Gray
    & $gitPath remote remove origin
}

# Prompt for Username
$username = Read-Host "Enter your GitHub Username"
if ([string]::IsNullOrWhiteSpace($username)) {
    Write-Host "[ERROR] Username cannot be empty." -ForegroundColor Red
    exit 1
}

$remoteUrl = "https://github.com/$username/dd-solo.git"
Write-Host "Adding remote origin: $remoteUrl" -ForegroundColor Gray
try {
    & $gitPath remote add origin $remoteUrl
} catch {
    Write-Host "[ERROR] Failed to add remote origin: $_" -ForegroundColor Red
    exit 1
}

# 3. BRANCH ESTABLISHMENT
Write-Host ""
Write-Host "[STEP 3] Setting Branch to 'main'" -ForegroundColor Yellow
try {
    & $gitPath branch -M main
    Write-Host "Branch renamed/established as 'main'." -ForegroundColor Gray
} catch {
    Write-Host "[ERROR] Failed to set branch to main: $_" -ForegroundColor Red
    exit 1
}

# 4. SECURE PUSH with Exception Handling
Write-Host ""
Write-Host "[STEP 4] Pushing to GitHub (Secure HTTPS)" -ForegroundColor Yellow
Write-Host "Attempting upstream synchronization..." -ForegroundColor Gray

$pushErrorOccurred = $false
$errorMsg = ""
try {
    # Run git push command directly in console to capture auth prompt or errors
    & $gitPath push -u origin main
} catch {
    $pushErrorOccurred = $true
    $errorMsg = $_.Exception.Message
}

# Double check status to see if it pushed successfully
$lastExit = $LASTEXITCODE
if ($lastExit -ne 0 -or $pushErrorOccurred) {
    Write-Host ""
    Write-Host "[ERROR] Secure push failed (Exit Code: $lastExit)." -ForegroundColor Red
    if ($errorMsg) { Write-Host "Details: $errorMsg" -ForegroundColor DarkRed }
    Write-Host "This usually happens due to one of the following:" -ForegroundColor Yellow
    Write-Host " 1. Authentication failure (Invalid username, password, or Personal Access Token)." -ForegroundColor Yellow
    Write-Host " 2. The remote repository 'dd-solo' has not been created yet." -ForegroundColor Yellow
    Write-Host " 3. Network resolution/proxy issues." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Please verify your GitHub credentials (PAT/SSH) and ensure the repository exists, then run:" -ForegroundColor Gray
    Write-Host "  git push -u origin main" -ForegroundColor Cyan
    exit 1
} else {
    Write-Host "Push completed successfully!" -ForegroundColor Green
}

# 5. ENVIRONMENT VERIFICATION
Write-Host ""
Write-Host "[STEP 5] Post-Push Security & Environment Verification" -ForegroundColor Yellow
Write-Host "Checking if local environment configuration/logs are leaked in the Git tree..." -ForegroundColor Gray

$leakedFiles = @()

# Check .env
$envTracked = & $gitPath ls-files .env 2>$null
if ($envTracked) {
    $leakedFiles += ".env"
}

# Check files under .antigravity/logs/
$logsTracked = & $gitPath ls-files .antigravity/logs/ 2>$null
if ($logsTracked) {
    $leakedFiles += ".antigravity/logs/"
}

if ($leakedFiles.Count -gt 0) {
    Write-Host "[DANGER] Security check FAILED!" -ForegroundColor Red
    Write-Host "The following ignored files/paths are tracked in your Git index:" -ForegroundColor Yellow
    foreach ($file in $leakedFiles) {
        Write-Host "  - $file" -ForegroundColor Yellow
    }
    Write-Host ""
    Write-Host "To resolve this and remove them from git tracking, run:" -ForegroundColor Gray
    Write-Host "  git rm --cached <filename>" -ForegroundColor Cyan
} else {
    Write-Host "Success: No local environment configuration (.env) or local log files (.antigravity/logs/) are tracked by Git." -ForegroundColor Green
}

Write-Host ""
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "                    PROCESS COMPLETED                     " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
