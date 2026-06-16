import haxe.Http;
import haxe.Json;

class SpotifyManager 
{
    private static inline var API_URL = "https://spotify.com";
    private static inline var TOKEN_URL = "https://accounts.spotify.com/api/token";
    
    public var currentSongName:String = "";
    public var currentArtist:String = "";
    public var isPlaying:Bool = false;

    public function new() {}

    // Step 1: Get a fresh Access Token using your Refresh Token
    private function refreshAccessToken(refreshToken:String, clientId:String, clientSecret:String):Void 
    {
        var req = new Http(TOKEN_URL);
        req.addParameter("grant_type", "refresh_token");
        req.addParameter("refresh_token", refreshToken);
        req.addParameter("client_id", clientId);
        req.addParameter("client_secret", clientSecret);
        
        req.onData = function(data:String) 
        {
            var response = Json.parse(data);
            fetchCurrentSong(response.access_token);
        };
        
        req.onError = function(error:String) {
            trace("Error refreshing token: " + error);
        };
        
        req.request(true); // true = POST request
    }

    // Step 2: Fetch the currently playing song using the Access Token
    private function fetchCurrentSong(accessToken:String):Void 
    {
        var req = new Http(API_URL);
        req.setHeader("Authorization", "Bearer " + accessToken);
        
        req.onData = function(data:String) 
        {
            if (data == null || data == "") 
            {
                isPlaying = false;
                return;
            }

            var json = Json.parse(data);
            isPlaying = json.is_playing;
            
            if (isPlaying && json.item != null) 
            {
                currentSongName = json.item.name;
                currentArtist = json.item.artists[0].name;
                trace("Now playing: " + currentSongName + " by " + currentArtist);
            } 
            else 
            {
                trace("No track currently playing.");
            }
        };

        req.onError = function(error:String) {
            trace("Error fetching track: " + error);
        };

        req.request(false); // false = GET request
    }
}