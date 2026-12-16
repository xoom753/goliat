require "rails_helper"

RSpec.describe PersonEjesResumen::DocxRendererService::InformeEjeTratamientoRenderer do
  let(:docx) { double }
  let(:report) { double(ubicacion: nil) }
  let(:translator) { double(stringify: "Translated") }
  subject(:renderer) do
    described_class.new(
      docx: docx,
      has_any_activity: true,
      person_ejes_resumen: report,
      informes_translator_service: translator
    )
  end

  it "renders an info table and applies document table styles" do
    info_table = double(common_table_rows: [ [ "Name", "Casey" ] ])
    allow(PersonEjesResumen::DocxRendererService::InfoTableRenderer).to receive(:new)
      .with(person_ejes_resumen: report).and_return(info_table)
    allow(renderer).to receive(:column_widths)
    cell_style_calls = []
    allow(renderer).to receive(:cell_style) { |*args| cell_style_calls << args }
    allow(renderer).to receive(:cols).and_return([ :first_col ])
    allow(renderer).to receive(:cells).and_return(:all_cells)
    allow(docx).to receive(:p)
    allow(docx).to receive(:table) do |rows, &style_block|
      expect(rows).to eq([ [ "Name", "Casey" ] ])
      renderer.instance_exec(&style_block)
    end

    expect(renderer).to receive(:column_widths).with([ 1200, 2400 ])

    renderer.info_table
    expect(cell_style_calls).to include([ :first_col, { bold: true } ])
    expect(cell_style_calls).to include([ :all_cells, { margins: { top: 10, bottom: 5, left: 0, right: 5 } } ])
    expect(docx).to have_received(:p)
  end

  it "uses the successful compliance summary when activities exist" do
    summary = double(info_si_cumple: nil)
    allow(PersonEjesResumen::FichaRendererService::SummaryRenderer).to receive(:new).and_return(summary)
    expect(docx).to receive(:p).with("TRANSLATED", { bold: true })
    expect(summary).to receive(:info_si_cumple)
    expect(docx).to receive(:p).with(no_args)

    renderer.info_summary
  end
end
