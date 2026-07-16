# frozen_string_literal: true

class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.references :task, null: false, foreign_key: true
      t.references :author, null: false, foreign_key: { to_table: :users }
      t.references :organization, null: false, foreign_key: true
      t.text :content, null: false
      t.timestamps
    end

    add_index :comments, :created_at
  end
end
