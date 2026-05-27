####################################################################################################
#       Author:       Anoop M C  
#       Date:         06/01/2019
#       Description:  Delete 120 days Inactive User accounts 
#       What it does: This script will delete users accounts, which are inactive more than 120 days 
#                     and export those users list to CSV file. 
#
####################################################################################################

$progresspreference='silentlycontinue'
$ErrorActionPreference = 'silentlycontinue'
Import-Module ActiveDirectory
$Date = (get-date)
$LogPath = "C:\ACSIND\DeletedUsers\"
$File = "Deleted_120daysInactiveAccounts_ACSIND_$(Get-Date -Format 'yyyy_MM_dd').CSV"
$exlcudeOU1 = "*OU=SuperUsers,DC=acsind,DC=com"
$exlcudeUser1 = "krbtgt"
$exlcudeUser2 = "notallowed@123"

$logonDate = (get-date).adddays(-120)
$createddate = (get-date).AddDays(-120)

$Users = Get-ADUser -filter { Enabled -eq $False -and passwordneverexpires -ne $true } -Properties Lastlogondate, PasswordLastSet, whencreated | 
? { 
    $_.samaccountname -notlike "*$" -and `
    $_.samaccountname -notlike "$exlcudeUser1" -and `
    $_.samaccountname -notlike "$exlcudeUser2" -and `
    $_.DistinguishedName -notlike $exlcudeOU1 -and `
    $_.LastLogonDate -lt $logonDate -and `
    $_.whencreated -le $createddate -and `
    $_.PasswordLastSet -le $logonDate
  }

$list = $Users | select Name, samaccountname, enabled, Lastlogondate, whencreated, PasswordLastSet 
$list  | Export-Csv $LogPath$File -NoTypeInformation
$users | remove-adobject –confirm:$False

exit