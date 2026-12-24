class AddUniqueIdentityToPersonActivities < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def up
    execute <<~SQL
      UPDATE people
      SET dni = btrim(dni)
      WHERE dni IS NOT NULL
        AND dni <> btrim(dni)
    SQL

    execute <<~SQL
      WITH ranked AS (
        SELECT id,
               person_id,
               coursable_type,
               coursable_id,
               mes,
               anio,
               cargo,
               qty_h,
               row_number() OVER (
                 PARTITION BY person_id, coursable_type, coursable_id, mes, anio, cargo
                 ORDER BY id
               ) AS duplicate_number
        FROM person_activities
      ),
      canonical_qty AS (
        SELECT person_id,
               coursable_type,
               coursable_id,
               mes,
               anio,
               cargo,
               (array_agg(qty_h ORDER BY id) FILTER (
                 WHERE qty_h IS NOT NULL AND btrim(qty_h) <> ''
               ))[1] AS qty_h
        FROM person_activities
        GROUP BY person_id, coursable_type, coursable_id, mes, anio, cargo
      )
      UPDATE person_activities
      SET qty_h = canonical_qty.qty_h
      FROM ranked, canonical_qty
      WHERE person_activities.id = ranked.id
        AND ranked.duplicate_number = 1
        AND person_activities.person_id = canonical_qty.person_id
        AND person_activities.coursable_type = canonical_qty.coursable_type
        AND person_activities.coursable_id = canonical_qty.coursable_id
        AND person_activities.mes = canonical_qty.mes
        AND person_activities.anio = canonical_qty.anio
        AND person_activities.cargo = canonical_qty.cargo
    SQL

    execute <<~SQL
      WITH duplicates AS (
        SELECT id,
               row_number() OVER (
                 PARTITION BY person_id, coursable_type, coursable_id, mes, anio, cargo
                 ORDER BY id
               ) AS duplicate_number
        FROM person_activities
      )
      DELETE FROM person_activities
      USING duplicates
      WHERE person_activities.id = duplicates.id
        AND duplicates.duplicate_number > 1
    SQL

    add_index :person_activities,
              [ :person_id, :coursable_type, :coursable_id, :mes, :anio, :cargo ],
              unique: true,
              name: "index_person_activities_on_unique_import_identity",
              algorithm: :concurrently
  end

  def down
    remove_index :person_activities,
                 name: "index_person_activities_on_unique_import_identity",
                 algorithm: :concurrently
  end
end
