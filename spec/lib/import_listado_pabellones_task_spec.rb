require "rails_helper"

RSpec.describe ImportListadoPabellonesTask do
  let(:sheet) { double }
  let(:xlsx) { double(sheets: [ "Sheet1" ]) }
  subject(:task) { described_class.new(xlsx) }

  def stub_rows(*data_rows)
    allow(xlsx).to receive(:sheet).with("Sheet1").and_return(sheet)
    stub_rows_on(sheet, *data_rows)
  end

  def stub_rows_on(target_sheet, *data_rows)
    allow(target_sheet).to receive(:each) do |&block|
      data_rows.map { |value| [ value ] }.each(&block)
    end
  end

  it "imports people under mapped pavilion and cell labels" do
    stub_rows(
      "PABELLON_A",
      "CELDA_A_001",
      "  CASEY EXAMPLE  ",
      "Total general"
    )

    expect { task.import! }.to output(/A\n    001/).to_stdout
    expect(PersonPabellonUpdate.count).to eq(1)
    expect(PersonPabellonUpdate.last).to have_attributes(
      nombres: "CASEY EXAMPLE",
      celda: "001",
      pabellon: "A"
    )
  end

  it "maps pavilion rows that match configured aliases directly" do
    stub_rows(
      "TRANSITORIA_2",
      "CELDA_Transitoria 2_003",
      "JAMIE EXAMPLE"
    )

    expect { task.import! }.to output(/Transitoria 2\n    003/).to_stdout
    expect(PersonPabellonUpdate.last).to have_attributes(
      nombres: "JAMIE EXAMPLE",
      celda: "003",
      pabellon: "Transitoria 2"
    )
  end

  it "uses configured specific cells and pavilion-prefix mappings" do
    stub_rows(
      "PABELLON_CHOFERES_G2",
      "CELDA_Choferes_CHOF_014",
      "MORGAN RIVERA",
      "CELDA_HABIT_001",
      "ALEX RIVERA"
    )

    expect { task.import! }.to output(/Choferes.*014.*Habitación Tercera Edad/m).to_stdout

    expect(PersonPabellonUpdate.order(:id).map { |update| [ update.nombres, update.celda, update.pabellon ] }).to eq([
      [ "MORGAN RIVERA", "014", "Choferes" ],
      [ "ALEX RIVERA", "Habitación Tercera Edad", "Choferes" ]
    ])
  end

  it "does not create records for blank rows or the total row" do
    stub_rows("TRANSITORIA_2", "CELDA_TRANSITORIA_2_002", "", "Total general")

    expect { task.import! }.to output.to_stdout

    expect(PersonPabellonUpdate.count).to eq(0)
  end

  it "ignores sheets listed in the configured ignore_sheets option, regardless of case" do
    included_sheet = double
    second_included_sheet = double
    ignored_sheets = Rails.application.config_for(:pabellones_list)[:ignore_sheets]
    excluded_sheet_names = ignored_sheets.map(&:swapcase)
    excluded_sheets = excluded_sheet_names.map { double }
    sheet_names = [ "Listado", "Anexo", *excluded_sheet_names ]
    sheets_by_name = {
      "Listado" => included_sheet,
      "Anexo" => second_included_sheet
    }
    sheets_by_name.merge!(excluded_sheet_names.zip(excluded_sheets).to_h)
    workbook = double(sheets: sheet_names)
    allow(workbook).to receive(:sheet) { |name| sheets_by_name.fetch(name) }
    stub_rows_on(included_sheet, "PABELLON_A", "CELDA_A_001", "CASEY EXAMPLE")
    stub_rows_on(second_included_sheet, "PABELLON_B", "CELDA_B_002", "JAMIE EXAMPLE")
    excluded_sheets.each_with_index do |sheet, index|
      stub_rows_on(sheet, "PABELLON_A", "CELDA_A_00#{index + 3}", "IGNORED SHEET PERSON")
    end

    expect { described_class.new(workbook).import! }.to output(/A.*001.*B.*002/m).to_stdout

    expect(PersonPabellonUpdate.order(:id).map(&:nombres)).to eq([ "CASEY EXAMPLE", "JAMIE EXAMPLE" ])
  end

  it "ignores person rows that appear before any pavilion or celda" do
    stub_rows(
      "ORPHAN PERSON",
      "PABELLON_A",
      "CELDA_A_001",
      "CASEY EXAMPLE"
    )

    expect { task.import! }.to output(/ignoring: ORPHAN PERSON.*A\n    001/m).to_stdout
    expect(PersonPabellonUpdate.count).to eq(1)
    expect(PersonPabellonUpdate.last).to have_attributes(
      nombres: "CASEY EXAMPLE",
      celda: "001",
      pabellon: "A"
    )
  end
end
