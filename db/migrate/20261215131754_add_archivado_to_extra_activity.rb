class AddArchivadoToExtraActivity < ActiveRecord::Migration[8.1]
  def change
    add_column :extra_activities, :archivado, :boolean, default: false
    add_index :extra_activities, :archivado
  end
end
