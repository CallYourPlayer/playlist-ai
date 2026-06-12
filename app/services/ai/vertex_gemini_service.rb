require "net/http"
require "json"
require "googleauth"

module Ai
  class VertexGeminiService
    PROJECT_ID = "playlist-ai-gemini"
    LOCATION   = "us-central1"
    MODEL      = "gemini-1.5-flash-001"

    ENDPOINT = "https://#{LOCATION}-aiplatform.googleapis.com/v1/projects/#{PROJECT_ID}/locations/#{LOCATION}/publishers/google/models/#{MODEL}:generateContent"

    SYSTEM_PROMPT = <<~PROMPT
      You are a backend service that interprets music requests.
      Return ONLY valid JSON using this schema:

      {
        "energy": "low | medium | medium-high | high",
        "tempo": { "min": number, "max": number },
        "genres": [string],
        "valence": number
      }
    PROMPT

    def interpret(user_prompt)
      token = fetch_access_token

      payload = {
        contents: [
          {
            role: "user",
            parts: [
              { text: "#{SYSTEM_PROMPT}\n\nUser prompt: #{user_prompt}" }
            ]
          }
        ]
      }.to_json

      uri = URI(ENDPOINT)
      request = Net::HTTP::Post.new(uri)
      request["Authorization"] = "Bearer #{token}"
      request["Content-Type"]  = "application/json"
      request.body = payload

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
        http.request(request)
      end

      parsed = JSON.parse(response.body)
      text = parsed.dig("candidates", 0, "content", "parts", 0, "text")

      raise "Invalid Vertex AI response: #{parsed.inspect}" unless text

      JSON.parse(text)
    end

    private

    def fetch_access_token
      scopes = ["https://www.googleapis.com/auth/cloud-platform"]
      authorizer = Google::Auth.get_application_default(scopes)
      authorizer.fetch_access_token!["access_token"]
    end
  end
end