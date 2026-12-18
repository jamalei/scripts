

#Import-Module ActiveDirectory -SkipEditionCheck

# Search Base for looking for users
$SearchBase = "DC=corp,DC=blackguam,DC=com"

# Set the Active Directory domain
$Domain = "corp.blackguam.com"

# Set CSV output path
$OutputFile = "C:\Users\jamalei\bin\emailUserReport.csv"

# Create output directory if it does not exist
$OutputFolder = Split-Path $OutputFile

if (!(Test-Path $OutputFolder)) {
    New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null
}

# Get domain Distinguished Name
$DomainDN = (Get-ADDomain -Identity $Domain).DistinguishedName

# Retrieve AD users matching company criteria
$Users = Get-ADUser `
    -SearchBase $DomainDN `
    -SearchScope Subtree `
    -Filter {
        Enabled -eq $true -and
        ((Company -eq "EE Black") -or
        (Company -eq "Black Construction"))
    } `
    -Properties EmailAddress, Company, Enabled |
    
    Select-Object `
        Name,
        SamAccountName,
        Enabled,
        @{Name="Email Address"; Expression={$_.EmailAddress}},
        Company

# Export results to CSV
$Users | Export-Csv `
    -Path $OutputFile `
    -NoTypeInformation `
    -Encoding UTF8

# Display report completion
Write-Host ""
Write-Host "Active Directory User Report Generated Successfully!" -ForegroundColor Green
Write-Host "Domain: $Domain"
Write-Host "Total Users Found: $($Users.Count)"
Write-Host "Report Location: $OutputFile"
Write-Host ""