@echo off
powershell "C:\Windows\PSScr\Daily\ADReplication.ps1"
powershell "C:\Windows\PSScr\Daily\USBAccess.ps1"
powershell -executionpolicy Bypass "C:\Windows\PSScr\Daily\MonitoringSA.ps1"
powershell -executionpolicy Bypass "C:\Windows\PSScr\Daily\Delete120daysInactiveUserAccounts.ps1"