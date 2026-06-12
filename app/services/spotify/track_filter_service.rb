module Spotify
  class TrackFilterService
    def initialize(tracks, features, ai_params)
      @tracks = tracks
      @features = features
      @ai = ai_params
    end

    def call
      min_bpm = @ai["tempo"]["min"] - 10
      max_bpm = @ai["tempo"]["max"] + 10
      target_valence = (@ai["valence"] * 0.85)

      @tracks.select do |track|
        f = @features[track["id"]]
        next false unless f

        f["tempo"].between?(min_bpm, max_bpm) &&
          (f["valence"] - target_valence).abs <= 0.25 &&
          f["energy"] >= 0.5
      end
    end
  end
end
``