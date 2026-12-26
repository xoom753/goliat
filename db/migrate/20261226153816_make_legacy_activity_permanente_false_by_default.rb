class MakeLegacyActivityPermanenteFalseByDefault < ActiveRecord::Migration[8.1]
  def change
    change_column :legacy_activities, :permanente, :boolean, default: false
  end
end
