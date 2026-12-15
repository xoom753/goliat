class PersonEjesResumen::DocxRendererService::InfoTableRenderer
    delegate :date_to_str,
             to: PersonEjesResumen

    delegate :delitos_array,
             :sentencias_array,
             :several_delitos?,
             :acumulacion_penas,
             to: :@person_ejes_resumen

    def initialize(person_ejes_resumen:)
        @person_ejes_resumen = person_ejes_resumen
    end

    def common_table_rows
        return @common_table_rows if @common_table_rows

        @common_table_rows = [
            [
                "Nombres:".upcase,
                @person_ejes_resumen.nombres.upcase
            ],
            [
                "Cédula de identidad:".upcase,
                @person_ejes_resumen.dni
            ]
        ]

        if @person_ejes_resumen.fecha_perdida_libertad.present?
            @common_table_rows << [
                "Fecha de pérdida de libertad:".upcase,
                date_to_str(@person_ejes_resumen.fecha_perdida_libertad)
            ]
        end

        if @person_ejes_resumen.fechas_ingresos_y_egresos.present?
            @person_ejes_resumen.fechas_ingresos_y_egresos_array.each do |ingreso_o_egreso|
                title_str, fecha_str = ingreso_o_egreso.split(":")
                @common_table_rows << [
                    "#{title_str.upcase}:",
                    fecha_str.strip
                ]
            end
        elsif @person_ejes_resumen.fecha_traslado.present?
            ubicacion_traslado_str = @person_ejes_resumen.ubicacion_traslado.present? ? " #{@person_ejes_resumen.ubicacion_traslado}" : nil
            @common_table_rows += [
                [
                    "Fecha de traslado#{ubicacion_traslado_str}:".upcase,
                    date_to_str(@person_ejes_resumen.fecha_traslado)
                ]
            ]
        end

        @common_table_rows += table_rows_delitos_y_penas
    end

    private

    def last_delito?(index)
        delitos_array.length <= index + 1
    end

    def table_rows_delitos_y_penas
        return @table_rows_delitos_y_penas if @table_rows_delitos_y_penas

        @table_rows_delitos_y_penas = []
        delitos_array.each_with_index do |delito, index|
            @table_rows_delitos_y_penas << [
                "Delito#{" #{index + 1}" if several_delitos?}:".upcase,
                delito
            ]
            @table_rows_delitos_y_penas << [
                "Sentencia#{" #{index + 1}" if several_delitos?}:".upcase,
                sentencias_array[index]
            ]
            if several_delitos? && last_delito?(index)
                @table_rows_delitos_y_penas << [
                    "Acumulación de penas:".upcase,
                    acumulacion_penas
                ]
            end
        end
        @table_rows_delitos_y_penas
    end
end
