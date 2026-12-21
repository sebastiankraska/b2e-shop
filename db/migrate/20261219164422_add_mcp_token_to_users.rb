class AddMcpTokenToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :mcp_token, :string
    add_index :users, :mcp_token, unique: true
  end
end
