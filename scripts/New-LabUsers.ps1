<#
.SYNOPSIS
    Bulk-creates lab users from a CSV into department OUs and security groups.

.DESCRIPTION
    Reads FirstName, LastName, Department and Title from a CSV. For each row it:
      1. Builds a logon name: first initial + last name, lowercase (Maria Lopez -> mlopez)
      2. Skips the user if that logon name already exists
      3. Creates the user in OU=<Department>,OU=Users,OU=Corp
      4. Adds the user to the GRP-<Department> security group
      5. Forces a password change at first logon
    Passwords are never stored in the CSV; one temporary password is prompted for securely.

.PARAMETER CsvPath
    Path to the CSV file (columns: FirstName, LastName, Department, Title).

.EXAMPLE
    .\New-LabUsers.ps1 -CsvPath .\lab-users.csv -WhatIf
    Dry run: shows what would be created without changing anything.

.EXAMPLE
    .\New-LabUsers.ps1 -CsvPath .\lab-users.csv
    Creates the users.

.NOTES
    Run on DC01 (or any machine with the RSAT ActiveDirectory module) as a domain admin.
#>
[CmdletBinding(SupportsShouldProcess)]   # gives the script -WhatIf and -Confirm for free
param(
    [Parameter(Mandatory)]
    [ValidateScript({ Test-Path $_ -PathType Leaf })]   # fail early if the file doesn't exist
    [string]$CsvPath
)

Import-Module ActiveDirectory -ErrorAction Stop

# --- Setup -----------------------------------------------------------------
# Read domain details from AD instead of hardcoding them, so the script works in any domain.
$domain    = Get-ADDomain
$domainDN  = $domain.DistinguishedName   # DC=corp,DC=duffel,DC=lab
$upnSuffix = $domain.DNSRoot             # corp.duffel.lab

$users = Import-Csv -Path $CsvPath
if (-not $users) { throw "CSV '$CsvPath' has no rows." }

# Make sure the CSV has every column we need before creating anything.
$required = 'FirstName', 'LastName', 'Department', 'Title'
$columns  = $users[0].PSObject.Properties.Name
$missing  = $required | Where-Object { $_ -notin $columns }
if ($missing) { throw "CSV is missing column(s): $($missing -join ', ')" }

# One temporary password for this batch. SecureString keeps it out of plain text in memory.
$password = Read-Host -AsSecureString -Prompt 'Temporary password for new users'

$created = 0; $skipped = 0; $failed = 0

# --- Main loop -------------------------------------------------------------
foreach ($u in $users) {
    $first = $u.FirstName.Trim()
    $last  = $u.LastName.Trim()
    $dept  = $u.Department.Trim()

    # Logon name: first initial + last name, lowercase, letters/digits only
    # (so "Liam O'Brien" becomes "lobrien", not "lo'brien").
    $sam    = ($first.Substring(0, 1) + $last).ToLower() -replace '[^a-z0-9]', ''
    $ouPath = "OU=$dept,OU=Users,OU=Corp,$domainDN"
    $group  = "GRP-$dept"

    # Skip duplicates instead of erroring out (makes the script safe to re-run).
    if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
        Write-Warning "SKIP  $sam already exists"
        $skipped++
        continue
    }

    # Catch typos in the Department column before trying to create the user.
    try {
        Get-ADOrganizationalUnit -Identity $ouPath -ErrorAction Stop | Out-Null
    }
    catch {
        Write-Warning "FAIL  $sam - department OU not found: $ouPath"
        $failed++
        continue
    }

    # ShouldProcess is what makes -WhatIf work: with -WhatIf it prints and returns $false.
    if ($PSCmdlet.ShouldProcess("$first $last ($sam) in $dept", 'Create AD user')) {
        try {
            $params = @{                     # "splatting": a readable way to pass many parameters
                Name                  = "$first $last"
                GivenName             = $first
                Surname               = $last
                DisplayName           = "$first $last"
                SamAccountName        = $sam
                UserPrincipalName     = "$sam@$upnSuffix"
                Path                  = $ouPath
                Department            = $dept
                Title                 = $u.Title
                AccountPassword       = $password
                Enabled               = $true
                ChangePasswordAtLogon = $true
                ErrorAction           = 'Stop'
            }
            New-ADUser @params
            Add-ADGroupMember -Identity $group -Members $sam -ErrorAction Stop

            Write-Host "OK    $sam created in $dept, added to $group" -ForegroundColor Green
            $created++
        }
        catch {
            # e.g. password doesn't meet complexity rules, or the group doesn't exist
            Write-Warning "FAIL  $sam - $($_.Exception.Message)"
            $failed++
        }
    }
}

# --- Summary ---------------------------------------------------------------
Write-Host "`nDone. Created: $created   Skipped: $skipped   Failed: $failed"