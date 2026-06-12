class HealthController < ApplicationController
  def index
    render json: { status: "ok", app: "PlaylistAI" }
  end
end
