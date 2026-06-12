module Deezer
  class QueryBuilder
    GENRE_QUERIES = {
      "electronic" => "electronic dance",
      "pop"        => "pop hits",
      "rock"       => "rock alternative",
      "indie"      => "indie pop",
      "dance"      => "dance club",
      "workout"    => "workout energy"
    }

    FALLBACK = "top hits"

 
	
	def self.from_ai(ai_params)
      genres = Array(ai_params["genres"])

      queries = genres.map do |genre|
        GENRE_QUERIES[genre]
      end.compact

      queries.presence || [FALLBACK]
    end


  end
end