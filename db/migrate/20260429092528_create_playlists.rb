class CreatePlaylists < ActiveRecord::Migration[8.1]
  def change
    create_table :playlists do |t|
      t.text :prompt
      t.json :ai_params
      t.json :tracks

      t.timestamps
    end
  end
end
