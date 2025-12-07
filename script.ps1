Using Module ".\Modules\Steam.psm1"
Using Module ".\Modules\ESDE.psm1"

$myConfig = Get-Content -Path "$($PSScriptRoot)\config.json" | ConvertFrom-Json

# Read meta information from Steam given some AppIds
$mySteamGameList = [Steam.GameLIST]::getGamesByAppIds($myConfig.appIds)

# Read and write 'gamelist.xml' originally written by ES-DE
$myESDEGameList = [ESDE.GameLIST]::readFromFile("$($PSScriptRoot)\Example\ES-DE\gamelists\steam\gamelist.xml")
$myESDEGameList.writeToFile("$($PSScriptRoot)\out.xml")

Write-Host "Done"