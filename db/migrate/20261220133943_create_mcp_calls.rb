class CreateMcpCalls < ActiveRecord::Migration[8.1]
  def change
    create_table :mcp_calls do |t|
      t.references :user, null: false, foreign_key: true
      t.string :tool, null: false
      t.json :arguments, null: false, default: {}
      t.integer :milliseconds, null: false
      t.timestamps
    end
  end
end
