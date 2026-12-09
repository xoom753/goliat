class CreateExtraActivityAuthorizations < ActiveRecord::Migration[8.1]
  def change
    create_table :extra_activity_authorizations do |t|
      t.text :details
      t.references :extra_activity, null: false, foreign_key: true

      t.timestamps
    end
  end
end
