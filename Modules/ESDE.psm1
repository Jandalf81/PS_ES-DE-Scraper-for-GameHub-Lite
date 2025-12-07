Class Game {
    #region Members
    [string]$Path
    [string]$Name
    [string]$Description
    [float]$Rating
    [nullable[datetime]]$ReleaseDate
    [string]$Developer
    [string]$Publisher
    [string]$Genre
    [string]$Players
    [int]$PlayCount
    [int]$PlayTime
    [nullable[datetime]]$LastPlayed
    #endregion Members

    #region Constructors
    Game() {}
    #endregion Constructors
}

Class GameLIST {
    #region Members
    [string]$alternativeEmulator
    [System.Collections.Generic.List[Game]]$gameList
    #endregion Members

    #region Constructors
    GameLIST() {
        $this.gameList = [System.Collections.Generic.List[Game]]::new()
    }
    #endregion Constructors

    #region Methods
    [void] writeToFile([string]$File) {
        # Create new XML Document
        $xml = [System.Xml.XmlDocument]::new()

        # TODO: somehow add both root elements to XML when writing...
        # if ($null -ne $this.alternativeEmulator) {
        #     $aE = $xml.CreateElement("alternativeEmulator")
        #     $xml.AppendChild($aE)
        # }
        
        # Add a root element "gameList"
        $gL = $xml.CreateElement("gameList")
        $xml.AppendChild($gL)

        # Add each game
        foreach ($game in $this.gameList) {
            # Create a new element "game"
            $g = $xml.CreateElement("game")
            
            # helper function
            function Add-Node([string]$Name, [string]$Value) {
                if ([string]::IsNullOrWhiteSpace($value)) { return }

                $node = $xml.CreateElement($Name)
                $node.InnerText = $Value
                $g.AppendChild($node)
            }

            # Add nodes with data to each "game"
            Add-Node -Name "path" -Value $game.Path
            Add-Node -Name "name" -Value $game.Name
            Add-Node -Name "desc" -Value $game.Description
            Add-Node -Name "rating" -Value $game.Rating
            if ($null -ne $game.ReleaseDate) { Add-Node -Name "releasedate" -Value $game.ReleaseDate.ToString("yyyyMMddTHHmmss") }
            Add-Node -Name "developer" -Value $game.Developer
            Add-Node -Name "publisher" -Value $game.Publisher
            Add-Node -Name "genre" -Value $game.Genre
            Add-Node -Name "players" -Value $game.players
            Add-Node -Name "playcount" -Value $game.PlayCount
            Add-Node -Name "playtime" -Value $game.PlayTime
            if ($null -ne $game.lastplayed) { Add-Node -Name "lastplayed" -Value $game.lastplayed.ToString("yyyyMMddTHHmmss") }

            # Append current "game" to "gameList"
            $gL.AppendChild($g)
        }

        # Prepare XML writer
        $writerSettings = [System.Xml.XmlWriterSettings]::new()
        $writerSettings.Indent = $true
        $writerSettings.IndentChars = "`t"
        $writerSettings.NewLineChars = "`n"
        $writerSettings.OmitXmlDeclaration = $false
        $writerSettings.Encoding = [System.Text.UTF8Encoding]::new($false) # no BOM

        # Write XML file
        $writer = [System.Xml.XmlWriter]::Create($File, $writerSettings)
        $xml.Save($writer)
        $writer.Close()
    }
    #endregion Methods

    #region Static Methods
    static [GameLIST] readFromFile([string]$File) {
        [GameLIST]$retObj = [GameLIST]::new()

        # ! ATTENTION !
        # gamelist.xml from ES-DE does sometimes contain TWO root elements. That is not valid and PS refuses to read those files directly as XML
        # That's why it is read as a text file first. Then, each root element is extracted from that.

        # Read the file as a single item
        $content = Get-Content -Path "$($File)" -Raw

        # Check if the file contains the root element "<alternativeEmulator>"
        $patternAlternativeEmulator = "(?'aE'<alternativeEmulator>[\s\S]*?<\/alternativeEmulator>)"
        if ($content -match $patternAlternativeEmulator) {
            # Extract data from that root element
            $aE = [xml]($Matches["aE"])
            $retObj.alternativeEmulator = $aE.alternativeEmulator.label
        }

        # Check if the file contains the root element "<gameList>"
        $patternGameList = "(?'gL'<gameList>[\s\S]*?<\/gameList>)"
        if ($content -match $patternGameList) {
            # Extract data from that root element
            $gL = [xml]($Matches["gL"])

            foreach ($game in $gL.gameList.game) {
                [Game]$myGame = [Game]::new()
                $myGame.Path = $game.path
                $myGame.Name = $game.name
                $myGame.Description = $game.desc
                $myGame.Rating = $game.rating
                $myGame.ReleaseDate = if ($null -ne $game.releasedate) { [datetime]::ParseExact($game.releasedate, "yyyyMMdd'T'HHmmss", $null) }
                $myGame.Developer = $game.developer
                $myGame.Publisher = $game.publisher
                $myGame.Genre = $game.genre
                $myGame.Players = $game.players
                $myGame.PlayCount = $game.playcount
                $myGame.PlayTime = $game.playtime
                $myGame.LastPlayed = if ($null -ne $game.lastplayed) { [datetime]::ParseExact($game.lastplayed, "yyyyMMdd'T'HHmmss", $null) }

                $retObj.gameList.Add($myGame)
            }
        }

        return $retObj
    }
    #endregion Static Methods
}