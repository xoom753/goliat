class AddSalidaPenitenciariaToOriginPersonLegalProcess < ActiveRecord::Migration[8.1]
  def change
    add_column :origin_person_legal_processes, :fecha_boleta_excarcelacion, :date
    add_column :origin_person_legal_processes, :boleta_excarcelacion, :string
    add_column :origin_person_legal_processes, :fecha_salida, :date
    add_column :origin_person_legal_processes, :motivo_salida, :string
  end
end
