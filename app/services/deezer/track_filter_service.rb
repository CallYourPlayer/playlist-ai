module Deezer
  class TrackFilterService
    def initialize(tracks, ai_params)
      @tracks = tracks
      @ai = ai_params
    end

    def call
      scored = @tracks.map { |t| [score(t), t] }
      sorted = scored.sort_by { |(s, _)| -s }.map(&:last)

      sorted.take(40).shuffle.take(20)
    end

    private

    def score(track)
      score = 0

      rank = track["rank"].to_i
      duration = track["duration"].to_i
      artist = track.dig("artist", "name").to_s.downcase
      title  = track["title"].to_s.downcase

      score += rank / 100_000
      score += 2 if duration.between?(120, 300)
      score -= 5 if duration > 480

      score -= 10 if artist.match?(/(karaoke|tribute|anthem|monster|dj mix|top|party)/)
      score += 2 if title.match?(/(focus|chill|energy|dance|work)/)

      score
    end
  end
end