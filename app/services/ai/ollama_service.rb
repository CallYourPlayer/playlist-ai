require "net/http"
require "json"

module Ai
  class OllamaService
    OLLAMA_URL = "http://localhost:11434/api/generate"
    MODEL = "llama3"

    
	SYSTEM_PROMPT = <<~PROMPT
	  You are a backend service.

	  You MUST respond with a SINGLE valid JSON object.
	  Do NOT include explanations, comments, markdown, or text.
	  Do NOT add trailing commas.
	  Do NOT wrap the JSON in backticks.

	  The JSON MUST follow EXACTLY this schema:

	  {
		"energy": "low | medium | medium-high | high",
		"tempo": { "min": number, "max": number },
		"genres": [string],
		"valence": number
	  }

	  Respond with JSON only.
	PROMPT


    def interpret(user_prompt)
      payload = {
        model: MODEL,
        prompt: "#{SYSTEM_PROMPT}\n\nUser prompt: #{user_prompt}",
		format: "json",
        stream: false
      }.to_json

      uri = URI(OLLAMA_URL)
      http = Net::HTTP.new(uri.host, uri.port)

      request = Net::HTTP::Post.new(uri)
      request["Content-Type"] = "application/json"
      request.body = payload

      response = http.request(request)
      parsed = JSON.parse(response.body)
	  
	  
	  # Ollama con format: "json" mette il risultato qui
	  JSON.parse(parsed["response"])


    rescue JSON::ParserError => e
      raise "Ollama returned invalid JSON: #{e.message}"
    end
  end
end