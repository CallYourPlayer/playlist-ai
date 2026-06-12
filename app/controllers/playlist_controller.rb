class PlaylistController < ApplicationController

	def new
	end
  
	def index
	  @playlists = Playlist.order(created_at: :desc)
	end

  
	def generate
		prompt = playlist_params.require(:prompt)

		# 1. AI → JSON musicale
		ai_service = Ai::OllamaService.new
		ai_params = ai_service.interpret(prompt)

		# 2. Deezer query
		queries = Deezer::QueryBuilder.from_ai(ai_params)

		# 3. Deezer search
		
		tracks = queries.flat_map do |q|
		  Deezer::SearchService.new(q).call
		end
		
		tracks = tracks.shuffle.uniq { |t| t["id"] }


		# 4. Filtro locale
		filtered = Deezer::TrackFilterService
		  .new(tracks, ai_params)
		  .call
		  
		playlist = Playlist.create!(
			prompt: prompt,
			ai_params: ai_params,
			tracks: serialize_tracks(filtered)
		)

		render json: {
		  id: playlist.id,
		  prompt: playlist.prompt,
		  tracks: playlist.tracks
		}
		rescue ActionController::ParameterMissing
		render json: { error: "Missing prompt" }, status: :bad_request
		rescue StandardError => e
		render json: { error: e.message }, status: :internal_server_error
	end
  
  

	def show
	  @playlist = Playlist.find(params[:id])
	end



  private
  
  
	def playlist_params
		params.permit(:prompt)
	end


  def serialize_tracks(tracks)
    tracks.map do |t|
      {
        title: t["title"],
        artist: t.dig("artist", "name"),
        preview_url: t["preview"],
        deezer_url: t["link"],
        cover_url: t.dig("album", "cover_medium"),
        duration: t["duration"]
      }
    end
  end
end