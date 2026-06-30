# frozen_string_literal: true

class CreateOrganizations < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.string :name
      t.string :slug

      t.timestamps
    end
    add_index :organizations, :name, unique: true
    add_index :organizations, :slug, unique: true
  end
end
