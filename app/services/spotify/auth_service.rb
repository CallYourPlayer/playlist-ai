require "net/http"
require "json"
require "base64"

module Spotify
  class AuthService
    TOKEN_URL = "https://accounts.spotify.com/api/token"

    def self.access_token
      auth = Base64.strict_encode64(
        "#{ENV['SPOTIFY_CLIENT_ID']}:#{ENV['SPOTIFY_CLIENT_SECRET']}"
      )

      uri = URI(TOKEN_URL)
      request = Net::HTTP::Post.new(uri)
      request["Authorization"] = "Basic #{auth}"
      request["Content-Type"] = "application/x-www-form-urlencoded"
      request.body = "grant_type=client_credentials"

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
        http.request(request)
      end

      JSON.parse(response.body)["access_token"]
    end
  end
end