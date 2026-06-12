require "net/http"
require "json"

module Deezer
  class SearchService
    SEARCH_URL = "https://api.deezer.com/search"

    def initialize(query, limit: 50)
      @query = query
      @limit = limit
    end

    def call
      uri = URI(SEARCH_URL)
      uri.query = URI.encode_www_form(
        q: @query,
        limit: @limit
      )

      response = Net::HTTP.get_response(uri)
      return [] unless response.code == "200"

      JSON.parse(response.body)["data"] || []
    rescue
      []
    end
  end
end