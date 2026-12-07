class AddSortIndexesToPersonActivities < ActiveRecord::Migration[8.1]
  def change
    add_index :person_activities, [ :anio, :mes ]
  end
end
