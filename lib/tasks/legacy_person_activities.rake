namespace :legacy_person_activities do
    desc 'Ex: PERSON="Lastname1 Lastname2 Name1 Name2" MONTH=1 YEAR=2017'
    task apoyo_area_laboral: :environment do
        since = Date.new(ENV["YEAR"].to_i, ENV["MONTH"].to_i)

        CreateApoyoAreaLaboralTask.new(
            since: since,
            person_name: ENV["PERSON"]
        ).run!
    end
end
