class ExtranjerosPresentesController < ApplicationController
    before_action :authenticate_user!

    def index
        @extranjeros_presentes = ExtranjeroPresente.all
    end
end
