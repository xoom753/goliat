namespace :application do
    task create_version: :environment do
        major = ENV["MAJOR_VERSION"] || 0
        minor = ENV["MINOR_VERSION"] || 0
        patch = ENV["PATCH_VERSION"] || "10a"
        build = ENV["BUILD_VERSION"] || `git describe --always --tags`

        version_string = "GOLIAT_VERSION = #{[ major.to_s, minor.to_s, patch.to_s ]}\n"
        build_string = "GOLIAT_BUILD = #{[ build.strip ]}\n"
        version_file = "#{Rails.root}/config/initializers/version.rb"

        File.open(version_file, "w") do |f|
            f.print(version_string)
            f.print(build_string)
        end
        $stderr.print(version_string)
        $stderr.print(build_string)
    end
end
