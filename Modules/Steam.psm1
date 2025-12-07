Class Game {
    #region Members
    [int]$AppId
    [string]$Type
    [string]$Name
    [string]$DetailedDescription
    [string]$AboutTheGame
    [string]$ShortDescription
    [string]$ImageHeader
    [string]$ImageCapsule
    [System.Collections.Generic.List[string]]$Developers
    [System.Collections.Generic.List[string]]$Publishers
    [int]$MetaCritic
    [System.Collections.Generic.List[string]]$Genres
    [System.Collections.Generic.List[string]]$Screenshots
    [nullable[datetime]]$ReleaseDate
    #endregion Members

    #region Constructors
    Game() {
        $this.Developers = [System.Collections.Generic.List[string]]::new()
        $this.Publishers = [System.Collections.Generic.List[string]]::new()
        $this.Genres = [System.Collections.Generic.List[string]]::new()
        $this.Screenshots = [System.Collections.Generic.List[string]]::new()
    }

    Game([int]$AppId) {
        $this.AppId = $AppId
        $this.Developers = [System.Collections.Generic.List[string]]::new()
        $this.Publishers = [System.Collections.Generic.List[string]]::new()
        $this.Genres = [System.Collections.Generic.List[string]]::new()
        $this.Screenshots = [System.Collections.Generic.List[string]]::new()

        [string]$uri = "https://store.steampowered.com/api/appdetails?appids=$($this.AppId)"

        $response = Invoke-WebRequest -Method Get -Uri $uri

        if ($response.StatusCode -eq 200) {
            $content = $response.Content | ConvertFrom-Json
            $data = $content."$($this.AppId)".data

            $this.Type = $data.type
            $this.Name = $data.name
            $this.DetailedDescription = $data.detailes_description
            $this.AboutTheGame = $data.about_the_game
            $this.ShortDescription = $data.short_description
            $this.ImageHeader = $data.header_image
            $this.ImageCapsule = $data.capsule_image
            # foreach ($developer in $data.developers) {$this.Developers.Add($developer)}
            $this.Developers = $data.developers
            # foreach ($publisher in $data.publishers) {$this.Publishers.Add($publisher)}
            $this.Publishers = $data.publishers
            $this.MetaCritic = $data.metacritic.score
            $this.Genres = $data.Genres.description
            $this.Screenshots = $data.screenshots.path_thumbnail
            $this.ReleaseDate = $data.release_date.date
        }
        else {
            throw "HTTP $($response.StatusCode): $($response.StatusDescription)"
        }
    }
    #endregion Constructors
}

Class GameLIST {
    #region Members
    [System.Collections.Generic.List[Game]]$Games
    #endregion Members

    #region Constructors
    GameLIST() {
        $this.games = [System.Collections.Generic.List[Game]]::new()
    }
    #endregion Constructors

    #region Static Methods
    static [GameLIST] getGamesByAppIds([int[]]$appIds) {
        [GameLIST]$retObj = [GameList]::new()

        foreach ($appId in $appIds) {
            [Game]$myGame = [Game]::new($appId)

            $retObj.Games.Add($myGame)
        }

        return $retObj
    }
    #endregion Static Methods
}