require "net/http"
require "json"

module Spotify
  class SearchService
    SEARCH_URL = "https://api.spotify.com/v1/search"

    GENRE_KEYWORDS = {
      "electronic" => %w[electronic edm dance house techno],
      "pop"        => %w[pop hit chart],
      "rock"       => %w[rock alternative indie],
      "indie"      => %w[indie alternative],
      "dance"      => %w[dance edm club],
      "hip-hop"    => %w[hip hop rap]
    }

    FALLBACK_KEYWORDS = %w[
      hit popular top chart
    ]

    def initialize(genres, limit: 50)
      @genres = Array(genres).map(&:downcase)
      @limit = limit
    end

    def call
      token = Spotify::AuthService.access_token

      keywords.each do |keyword|
        tracks = search_with_keyword(token, keyword)
        return tracks if tracks.any?
      end

      []
    end

    private

    def keywords
      @genres.flat_map { |g| GENRE_KEYWORDS[g] || [] }
             .presence || FALLBACK_KEYWORDS
    end

    def search_with_keyword(token, keyword)
      uri = URI(SEARCH_URL)
      uri.query = URI.encode_www_form(
        q: keyword,
        type: "track",
        market: "US",
        limit: @limit
      )

      response = Net::HTTP.get_response(
        uri,
        {
          "Authorization" => "Bearer #{token}",
          "Accept" => "application/json"
        }
      )

      return [] unless response.code == "200"

      JSON.parse(response.body)
          .dig("tracks", "items") || []
    rescue
      []
    end
  end
end