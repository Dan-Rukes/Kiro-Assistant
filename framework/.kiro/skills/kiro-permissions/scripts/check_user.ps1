# check_user.ps1
# ==============
# Checks a single user's access-tier AD group membership by username (SamAccountName).
# Returns access status, tier(s), and user details from Active Directory.
#
# Usage:
#   .\check_user.ps1 -Username "jdoe"
#   .\check_user.ps1 -Username "jdoe" -Quiet
#
# ADAPT: set $kiroPattern below to your real access-tier AD group prefix.
#
# Requirements:
#   - ActiveDirectory PowerShell module
#   - Domain-joined Windows machine

param(
    [Parameter(Mandatory=$true)]
    [Alias("SamAccountName")]
    [string]$Username,

    [switch]$Quiet   # Minimal output — just Yes/No and tier
)

Import-Module ActiveDirectory -ErrorAction Stop

# ADAPT: set this to your real access-tier AD group prefix
$kiroPattern = "<AD-GROUP-PREFIX>"

# Look up the user
try {
    $user = Get-ADUser $Username -Properties DisplayName, Title, Mail, Manager, MemberOf, Department -ErrorAction Stop
} catch {
    Write-Error "Could not find user with username: $Username"
    exit 1
}

# Check for Kiro group membership
$kiroGroups = $user.MemberOf | Where-Object { $_ -match $kiroPattern }

$hasAccess = if ($kiroGroups) { "YES" } else { "NO" }

# Extract tier names from group CNs
$tiers = @()
$groupNames = @()
if ($kiroGroups) {
    foreach ($group in $kiroGroups) {
        if ($group -match "CN=$kiroPattern-([^,]+)") {
            $tiers += $matches[1]
        }
        if ($group -match 'CN=([^,]+)') {
            $groupNames += $matches[1]
        }
    }
}

$tierString = $tiers -join ", "
$groupString = $groupNames -join ", "

# Get manager name
$managerName = ""
if ($user.Manager) {
    try {
        $managerName = (Get-ADUser $user.Manager -Properties DisplayName).DisplayName
    } catch {
        $managerName = "(could not resolve)"
    }
}

# Output
if ($Quiet) {
    if ($kiroGroups) {
        Write-Output "$hasAccess|$tierString"
    } else {
        Write-Output "$hasAccess"
    }
} else {
    Write-Host ""
    Write-Host "=== Kiro Access Check ===" -ForegroundColor Cyan
    Write-Host "User:     $Username"
    Write-Host "Name:     $($user.DisplayName)"
    Write-Host "Title:    $($user.Title)"
    Write-Host "Email:    $($user.Mail)"
    Write-Host "Manager:  $managerName"
    Write-Host "Dept:     $($user.Department)"
    Write-Host ""

    if ($kiroGroups) {
        Write-Host "Kiro Access: " -NoNewline
        Write-Host "YES" -ForegroundColor Green
        Write-Host "Tiers:       $tierString"
        Write-Host "Groups:      $groupString"
    } else {
        Write-Host "Kiro Access: " -NoNewline
        Write-Host "NO" -ForegroundColor Red
    }
    Write-Host ""
}
