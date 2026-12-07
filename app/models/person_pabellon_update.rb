class PersonPabellonUpdate < ApplicationRecord
    attr_accessor :nombres_str

    before_save :set_nombres

    private

    ##
    # remove whitespaces, eg
    # ALQUINGA ALTAMIRANO   MATEO GABRIEL => ALQUINGA ALTAMIRANO MATEO GABRIEL
    def set_nombres
        return if nombres_str.blank?

        self.nombres = nombres_str.split(" ").join(" ")
    end
end
