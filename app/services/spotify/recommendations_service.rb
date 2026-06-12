require "net/http"
require "json"

module Spotify
  class RecommendationsService
    SPOTIFY_RECOMMENDATIONS_URL = "https://api.spotify.com/v1/recommendations"
    SPOTIFY_SEARCH_URL = "https://api.spotify.com/v1/search"

    def initialize(ai_params)
      @ai_params = ai_params
    end

	def call
	  token = Spotify::AuthService.access_token
	  seed = seed_track_id(token)

	  return [] unless seed

	  tracks = fetch_recommendations(token, spotify_params(seed))

	  # ✅ fallback automatico se troppo restrittivo
	  if tracks.empty?
		fallback_params = {
		  seed_tracks: seed,
		  limit: 10,
		  market: "US"
		}
		tracks = fetch_recommendations(token, fallback_params)
	  end

	  tracks
	end

	def fetch_recommendations(token, params)
	  uri = URI(SPOTIFY_RECOMMENDATIONS_URL)
	  uri.query = URI.encode_www_form(params)

	  response = Net::HTTP.get_response(
		uri,
		{
		  "Authorization" => "Bearer #{token}",
		  "Accept" => "application/json"
		}
	  )

	  return [] unless response.code == "200"

	  JSON.parse(response.body).fetch("tracks", [])
	end

    private

    # ============================
    # Seed handling (robusto)
    # ============================

    def seed_track_id(token)
      keyword = safe_genres.first || "pop"

      uri = URI(SPOTIFY_SEARCH_URL)
      uri.query = URI.encode_www_form(
        q: keyword,
        type: "track",
        market: "US",
        limit: 1
      )

      response = Net::HTTP.get_response(
        uri,
        {
          "Authorization" => "Bearer #{token}",
          "Accept" => "application/json"
        }
      )

      return fallback_seed_track unless response.code == "200"

      body = JSON.parse(response.body)
      body.dig("tracks", "items", 0, "id") || fallback_seed_track
    rescue JSON::ParserError, StandardError
      fallback_seed_track
    end

    def fallback_seed_track
      # Seed globale e affidabile (mai fallisce)
      "4cOdK2wGLETKBW3PvgPWqT" # Imagine Dragons – Believer
    end

    # ============================
    # Recommendation parameters
    # ============================

	def spotify_params(seed_track)
	  tempo = @ai_params["tempo"]

	  {
		seed_tracks: seed_track,
		min_tempo: [tempo["min"] - 5, 60].max,
		max_tempo: [tempo["max"] + 5, 200].min,
		target_valence: (@ai_params["valence"] * 0.85).round(2),
		limit: 10,
		market: "US"
	  }
	end

    # ============================
    # Genre sanitization
    # ============================

    def safe_genres
      allowed = %w[
        pop rock electronic dance edm indie alternative
        hip-hop hiphop fitness workout
      ]

      ai_genres = Array(@ai_params["genres"])
                    .map { |g| g.to_s.strip.downcase }

      valid = ai_genres & allowed
      valid.presence || ["pop"]
    end
  end
end