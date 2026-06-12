# app/services/ai/gemini_service.rb
require "net/http"
require "json"

module Ai
  class GeminiService
    ENDPOINT = "https://europe-west1-aiplatform.googleapis.com/v1/projects/playlist-ai-gemini/locations/europe-west1/publishers/google/models/gemini-1.0-pro:generateContent"

    SYSTEM_PROMPT = <<~PROMPT
      You are a backend service that interprets music requests.
      Return ONLY valid JSON using this schema:

      {
        "energy": "low | medium | medium-high | high",
        "tempo": { "min": number, "max": number },
        "genres": [string],
        "valence": number
      }

      The response must be valid JSON.
      Do not include explanations or comments.
    PROMPT

    def interpret(user_prompt)
      uri = URI("#{ENDPOINT}?key=#{ENV['GEMINI_API_KEY']}")

      payload = {
        contents: [
          {
            parts: [
              {
                text: "#{SYSTEM_PROMPT}\n\nUser prompt: #{user_prompt}"
              }
            ]
          }
        ]
      }.to_json

      response = Net::HTTP.post(
        uri,
        payload,
        "Content-Type" => "application/json"
      )

      parsed = JSON.parse(response.body)
	  
	  
	  puts "=== RAW GEMINI RESPONSE ==="
	  pp parsed
	  puts "==========================="

      text = parsed.dig("candidates", 0, "content", "parts", 0, "text")
	  
	  
      unless text.is_a?(String)
        raise "Gemini response missing text field: #{parsed.inspect}"
      end


      JSON.parse(text)
    end
  end
end