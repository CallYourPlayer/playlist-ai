require "net/http"
require "json"

module Spotify
  class AudioFeaturesService
    FEATURES_URL = "https://api.spotify.com/v1/audio-features"

    def initialize(track_ids)
      @track_ids = track_ids.take(100)
    end

    def call
      token = Spotify::AuthService.access_token

      uri = URI(FEATURES_URL)
      uri.query = URI.encode_www_form(ids: @track_ids.join(","))

      response = Net::HTTP.get_response(
        uri,
        {
          "Authorization" => "Bearer #{token}",
          "Accept" => "application/json"
        }
      )

      return {} unless response.code == "200"

      JSON.parse(response.body)["audio_features"]
          .compact
          .index_by { |f| f["id"] }
    end
  end
end