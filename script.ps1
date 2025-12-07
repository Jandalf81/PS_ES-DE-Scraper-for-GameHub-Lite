Using Module ".\Modules\Steam.psm1"
Using Module ".\Modules\ESDE.psm1"

$myConfig = Get-Content -Path "$($PSScriptRoot)\config.json" | ConvertFrom-Json

#$mySteamGameList = [Steam.GameLIST]::getGamesByAppIds($myConfig.appIds)


$myESDEGameList = [ESDE.GameLIST]::readFromFile("$($PSScriptRoot)\Example\ES-DE\gamelists\steam\gamelist.xml")
$myESDEGameList.writeToFile("$($PSScriptRoot)\out.xml")

Write-Host "Fertig"