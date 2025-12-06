class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name
      t.string :email
      t.integer :role, :default => 0
      t.string :password_digest
      t.string :auth_token

      t.timestamps
    end
    add_index :users, :email
    add_index :users, :auth_token
  end
end
