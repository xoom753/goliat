require "rails_helper"

RSpec.describe ImportBateriaIndicadoresJob, type: :job do
  it "imports the stored workbook and purges it after a successful import" do
    blob = instance_double(ActiveStorage::Blob)
    file = instance_double(Tempfile, path: "/tmp/bateria.xlsx")
    workbook = double("workbook")
    importer = instance_double(ImportBateriaIndicadoresTask, import!: nil)

    expect(blob).to receive(:open).and_yield(file)
    expect(Roo::Spreadsheet).to receive(:open).with("/tmp/bateria.xlsx", extension: :xlsx).and_return(workbook)
    expect(ImportBateriaIndicadoresTask).to receive(:new).with(workbook).and_return(importer)
    expect(blob).to receive(:purge)

    described_class.perform_now(blob)
  end

  it "preserves the uploaded workbook when importing fails" do
    blob = instance_double(ActiveStorage::Blob)
    file = instance_double(Tempfile, path: "/tmp/bateria.xlsx")
    workbook = double("workbook")
    importer = instance_double(ImportBateriaIndicadoresTask)

    expect(blob).to receive(:open).and_yield(file)
    allow(Roo::Spreadsheet).to receive(:open).and_return(workbook)
    allow(ImportBateriaIndicadoresTask).to receive(:new).and_return(importer)
    expect(importer).to receive(:import!).and_raise("invalid workbook")
    expect(blob).not_to receive(:purge)

    expect { described_class.perform_now(blob) }.to raise_error("invalid workbook")
  end
end
