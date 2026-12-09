namespace :application do
    task create_version: :environment do
        major = ENV["MAJOR_VERSION"] || 0
        minor = ENV["MINOR_VERSION"] || 0
        patch = ENV["PATCH_VERSION"] || 1
        build = ENV["BUILD_VERSION"] || `git describe --always --tags`

        version_string = "GOLIAT_VERSION = #{[major.to_s, minor.to_s, patch.to_s, build.strip]}\n"
        version_file = "#{Rails.root}/config/initializers/version.rb"

        File.open(version_file, "w") {|f| f.print(version_string) }
        $stderr.print(version_string)
    end
end
