class AddPermanenteToLegacyActivity < ActiveRecord::Migration[8.1]
  def change
    add_column :legacy_activities, :permanente, :boolean
  end
end
