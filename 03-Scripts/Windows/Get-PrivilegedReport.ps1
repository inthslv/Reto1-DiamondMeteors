# Script de Auditoría de Privilegios - Reto 1
Import-Module ActiveDirectory

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "   REPORTE DE CUENTAS PRIVILEGIADAS Y/O INACTIVAS" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host "`n[+] Miembros del grupo Domain Admins:" -ForegroundColor Yellow
Get-ADGroupMember -Identity "Domain Admins" | Select-Object Name, SamAccountName

Write-Host "`n[+] Miembros del grupo Administrators local:" -ForegroundColor Yellow
Get-ADGroupMember -Identity "Administrators" | Select-Object Name, SamAccountName

$LimitDate = (Get-Date).AddDays(-30)
Write-Host "`n[+] Cuentas inactivas (Último inicio de sesión antes de $LimitDate):" -ForegroundColor Yellow
Get-ADUser -Filter {LastLogonDate -lt $LimitDate -and Enabled -eq $true} -Properties LastLogonDate | Select-Object Name, SamAccountName, LastLogonDate