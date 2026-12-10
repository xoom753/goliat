class CreatePersonStudentables < ActiveRecord::Migration[8.1]
  def change
    create_table :person_studentables do |t|
      t.references :person, null: false, foreign_key: true
      t.integer :educacion, default: 0
      t.string :detalle

      t.datetime "created_at", null: false
    end
  end
end
