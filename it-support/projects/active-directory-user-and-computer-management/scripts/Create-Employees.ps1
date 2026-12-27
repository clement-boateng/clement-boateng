
Import-Module ActiveDirectory

$Employees = Import-Csv "C:\Scripts\employees.csv"

$Password = Read-Host "Enter temporary password" -AsSecureString

$GroupMapping = @{
    "Management"          = "Management_SG"
    "HR"                  = "HR_SG"
    "Finance"             = "Finance_SG"
    "Sales and Marketing" = "Sales and Marketing_SG"
    "Operations"          = "Operational_SG"
}

$GroupOU = "OU=Security Group,OU=opt,DC=opt,DC=local"

foreach ($Employee in $Employees) {

    $FullName = "$($Employee.FirstName) $($Employee.LastName)"
    $Username = $Employee.Username
    $Department = $Employee.Department

    $OU = "OU=Users,OU=$Department,OU=opt,DC=opt,DC=local"

    $GroupName = $GroupMapping[$Department]

    try {
        $Group = Get-ADGroup `
            -Filter {Name -eq $GroupName} `
            -SearchBase $GroupOU `
            -ErrorAction Stop

        if (-not $Group) {
            throw "Security group not found: $GroupName"
        }

        Get-ADOrganizationalUnit `
            -Identity $OU `
            -ErrorAction Stop | Out-Null

        $ExistingUser = Get-ADUser `
            -Filter {SamAccountName -eq $Username} `
            -ErrorAction Stop

        if (-not $ExistingUser) {

            New-ADUser `
                -Name $FullName `
                -GivenName $Employee.FirstName `
                -Surname $Employee.LastName `
                -DisplayName $FullName `
                -SamAccountName $Username `
                -UserPrincipalName "$Username@opt.local" `
                -Department $Department `
                -Path $OU `
                -AccountPassword $Password `
                -Enabled $true `
                -ChangePasswordAtLogon $true `
                -ErrorAction Stop

            Write-Host "CREATED: $FullName" -ForegroundColor Green

        }
        else {
            Write-Host "EXISTS: $FullName" -ForegroundColor Yellow
        }

        Add-ADGroupMember `
            -Identity $Group.DistinguishedName `
            -Members $Username `
            -ErrorAction Stop

        Write-Host "SUCCESS: $FullName - $Department" -ForegroundColor Green

    }
    catch {
        Write-Host "ERROR: $FullName - $_" -ForegroundColor Red
    }
}

Write-Host "Employee processing completed." -ForegroundColor Cyan
