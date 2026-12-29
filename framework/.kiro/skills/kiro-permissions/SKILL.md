---
name: kiro-permissions
description: Check Active Directory group membership for access tiers — single-user lookup by username or a full org-tree audit under a given manager. Use when the user says 'check access', 'who has access', 'AD group membership', 'audit access', or asks whether a user belongs to a tier group.
---

# AD Access / Group Membership Checker

Checks Active Directory group membership for a set of "tier" groups. Supports single-user
lookup by username (SamAccountName) or a full department audit under a manager's org tree.

> NOTE: adapt for your environment. This skill is a **template example** of an AD-membership
> checker. Before using it, set:
> - `$kiroPattern` in both scripts to your real AD group prefix (the placeholder is a
>   generic access-tier prefix).
> - `$ManagerUsername` default in `audit_org.ps1` to the org root you audit under.
> - `$OutputPath` default to a real path in your workspace.
> - The tier table and access-request process below to your org's real groups and process.

## Scripts

| Script | Purpose |
|--------|---------|
| `.kiro/skills/kiro-permissions/scripts/check_user.ps1` | Check a single user's access by username |
| `.kiro/skills/kiro-permissions/scripts/audit_org.ps1` | Full org audit — exports CSV of everyone under a manager with access status |

## Access Tiers (example — replace with your groups)

| AD Group | Tier |
|----------|------|
| `<PREFIX>-Dev` | Dev |
| `<PREFIX>-Power` | Power |
| `<PREFIX>-Pro` | Pro |
| `<PREFIX>-Pro-Plus` | Pro-Plus |

Users can be in multiple groups simultaneously. The tier output shows all groups a user
belongs to.

## How to Use It

### Check a Single User

```powershell
$root = "{{WORKSPACE_ROOT}}"

# Check by username — returns access status and tier(s)
powershell -NoProfile -ExecutionPolicy Bypass -File "$root\.kiro\skills\kiro-permissions\scripts\check_user.ps1" -Username "jdoe"

# Quiet mode — just returns Yes/No + tier (for piping)
powershell -NoProfile -ExecutionPolicy Bypass -File "$root\.kiro\skills\kiro-permissions\scripts\check_user.ps1" -Username "jdoe" -Quiet
```

### Full Org Audit

```powershell
$root = "{{WORKSPACE_ROOT}}"

# Audit entire org under the default manager — exports to CSV
powershell -NoProfile -ExecutionPolicy Bypass -File "$root\.kiro\skills\kiro-permissions\scripts\audit_org.ps1"

# Audit under a specific manager (by username), custom output
powershell -NoProfile -ExecutionPolicy Bypass -File "$root\.kiro\skills\kiro-permissions\scripts\audit_org.ps1" -ManagerUsername "msmith" -OutputPath "$root\data\access-audit.csv"
```

**Output:** CSV with columns: Username, Name, Title, Email, Manager, Department, Access, Tier. Also
prints a summary + tier breakdown to console. A large org (~400 users) takes ~2-3 minutes.

## Parameters

### check_user.ps1
| Parameter | Required | Description |
|-----------|----------|-------------|
| `-Username` | Yes | The username (SamAccountName) to check. Also accepts `-SamAccountName` as alias. |
| `-Quiet` | No | Minimal output — just `Yes|No` and tier string |

### audit_org.ps1
| Parameter | Required | Description |
|-----------|----------|-------------|
| `-ManagerUsername` | No | Username of the org root (set a sensible default in the script) |
| `-OutputPath` | No | CSV output path |

## Access Request Process (replace with your org's process)

1. Open an access-request ticket in your org's system
2. Request the appropriate tier group membership
3. Manager approval
4. Complete any downstream account activation
5. Install the client software from your org's software portal

## Known Limitations

- **Nested group membership:** The scripts check `MemberOf` (direct membership only). Users in
  a group via a nested group won't be detected.
- **Manager DN parsing:** Some AD accounts have special characters in manager DNs that can
  cause errors on individual branches. The audit script continues and reports an error count.
- **AD module required:** The ActiveDirectory PowerShell module must be available (standard on
  domain-joined Windows machines).

## Dependencies

- Windows domain-joined machine
- ActiveDirectory PowerShell module (auto-imports on first use)
- Network access to domain controllers
