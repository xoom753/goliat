class BateriaIndicadoresController < ApplicationController
    before_action :authenticate_user!

    def new
    end

    def create
        bateria_params = params.expect(bateria_indicadores: :bateria)
        xlsx = Roo::Spreadsheet.open(
            bateria_params[:bateria].path,
            extension: :xlsx
        )
        import_task = ImportBateriaIndicadoresTask.new(xlsx)
        import_task.import!
        redirect_to origin_people_path, notice: "#{import_task.import_count} registros procesados"
    end
end
