class ApiController < ApplicationController
    before_action :authenticate_user!

    def people
        results = Person.where(
            "nombres ILIKE :query OR dni LIKE :query",
            query: "%#{params[:q]}%"
        ).limit(20)
        json_results = results.map do |result|
            {
                text: "#{result.nombres} «#{result.pabellon_y_celda}» #{result.dni}",
                value: result.id
            }
        end
        render json: json_results
    end

    def legacy_people
        query = params[:q].to_s
        results = LegacyPerson.where("nombres ILIKE ?", "%#{query}%")
        if query.match?(/\A\d+\z/)
            results = results.or(LegacyPerson.where(id: query.to_i))
        end
        results = results.limit(20)
        json_results = results.map do |result|
            {
                text: "#{result.nombres} - (uuid #{result.id})",
                value: result.id
            }
        end
        render json: json_results
    end
end
