class ImportListadoPabellonesJob < ApplicationJob
  queue_with_priority 100

  def perform(blob)
    blob.open do |file|
      xlsx = Roo::Spreadsheet.open(file.path, extension: :xlsx)
      ImportListadoPabellonesTask.new(xlsx).import!
    end
    blob.purge
  end
end
