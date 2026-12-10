module PersonStudentableHelper
    def person_studentable_educacion_for_select
        PersonStudentable.educacions.map do |v, k|
            [ k, v.titleize ]
        end
    end
end
