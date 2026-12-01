class AddNameToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :name, :string

    # Accounts from before this get their e-mail address as a name.
    up_only { execute "UPDATE users SET name = email_address" }
    change_column_null :users, :name, false
  end
end
