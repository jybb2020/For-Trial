####################################################################################################
#       Author:       Anoop M C  
#       Date:         Dec/2018
#       Description:  User Accounts list which mor than 90 days inactive
#       What it does: This script will drop the list of 90 days inactive user accounts into 
#                     the sftp server of AIM.
####################################################################################################


Import-Module ActiveDirectory
Import-Module Posh-SSH
$Date = (get-date)
$LogPath = "C:\ACSIND\DisabledUsers\"
$File = "InactiveUsersAccounts_ACSIND_$(Get-Date -Format 'yyyy_MM_dd').CSV"
$File1 = "InactiveUsersAuditDetl_ACSIND_$(Get-Date -Format 'yyyy_MM_dd').CSV"
$exlcudeOU1 = "*OU=SuperUsers,DC=acsind,DC=com"
$exlcudeOU2 = "*CN=Builtin,DC=acsind,DC=com"
#$exlcudeOU3 = "*OU=Disable login 90 days,DC=acsind,dc=com"
$AD_ACCOUNT = "ACSIND-AD"
$Source     = "ACSIND-ADFeed"

$logonDate = (get-date).adddays(-90)
$createddate = (get-date).AddDays(-90)


$Users = Get-ADUser -filter { Enabled -eq $true -and passwordneverexpires -ne $true } -Properties Lastlogondate, PasswordLastSet, whencreated, HomePhone | 
? { 
    $_.samaccountname -notlike "*$" -and `
    $_.DistinguishedName -notlike $exlcudeOU1 -and `
    $_.DistinguishedName -notlike $exlcudeOU2 -and `
    $_.LastLogonDate -lt $logonDate -and `
    $_.whencreated -le $createddate -and `
    $_.PasswordLastSet -le $logonDate -and `
    $_.HomePhone -ne "1"
  }

$Users | select @{label='UserID';expression={$_.SamAccountName}},
                @{label='AD_ACCOUNT';expression={$AD_ACCOUNT}},
                @{label='Source';expression={$Source}} |
         Export-Csv $LogPath$File -NoTypeInformation

#Copy To SFTP

$user = "addropfeed"
$pass = ConvertTo-SecureString "Mxxn77!4kg" -AsPlainText -force
$Crd = New-Object System.Management.Automation.PSCredential -ArgumentList $user, $pass

Set-SCPFile -ComputerName 192.168.23.155 -Credential $Crd -RemotePath '/home/jdbcuser/ADFeed/Input/' -LocalFile $LogPath$File

#Date Details

$users | select SamAccountName, Name, Lastlogondate, PasswordLastSet, whencreated | Export-Csv $LogPath$File1 -NoTypeInformation