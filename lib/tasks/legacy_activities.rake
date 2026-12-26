namespace :legacy_activities do
    task default_legacy_activities_to_temporal: :environment do
        LegacyActivity.find_each do |legacy_activity|
            unless legacy_activity.permanente?
                legacy_activity.update!(permanente: false)
            end
        end
    end
end
