require "rails_helper"

RSpec.describe PersonActivity::AutorizacionRendererService do
  let(:activity) { double("extra activity", person_activities: person_activities) }
  let(:person_activities) { double(sorted: sorted_activities) }
  let(:sorted_activities) { [] }
  let(:autorizacion) do
    double(
      n_autorizacion: "abc-123",
      fecha_autorizacion: "lunes 1 de enero"
    )
  end
  subject(:renderer) { described_class.new(activity: activity, autorizacion: autorizacion) }

  it "formats the authorization number and date in uppercase" do
    allow(I18n).to receive(:t).with(
      "extra_activity_autorizacion.autorizacion_number",
      n_autorizacion: "ABC-123",
      fecha_autorizacion: "LUNES 1 DE ENERO"
    ).and_return("AUTORIZACIÓN ABC-123")

    expect(renderer.autorizacion_number).to eq("AUTORIZACIÓN ABC-123")
  end

  it "returns the configured recipient lines" do
    expect(I18n).to receive(:t).with("extra_activity_autorizacion.sres").and_return("Señores")
    expect(I18n).to receive(:t).with("extra_activity_autorizacion.policia").and_return("Policía")
    expect(I18n).to receive(:t).with("extra_activity_autorizacion.asp").and_return("ASP")
    expect(I18n).to receive(:t).with("extra_activity_autorizacion.presente").and_return("Presente")

    expect(renderer.destinatario_lines).to eq([ "Señores", "Policía", "ASP", "Presente" ])
  end

  it "provides the participant table headers and rows in sorted order" do
    first_person = double(nombres: "Ana Example", dni: "111", pabellon: "A", celda: "1")
    second_person = double(nombres: "Bea Example", dni: "222", pabellon: "B", celda: "2")
    first = double(person: first_person)
    second = double(person: second_person)
    allow(person_activities).to receive(:sorted).and_return([ first, second ])

    expect(renderer.table_headers).to eq([ "No.", "Nombres", "Cédula", "Pabellón" ])
    expect(renderer.table_rows).to eq([
      [ 1, "Ana Example", "111", "A - 1" ],
      [ 2, "Bea Example", "222", "B - 2" ]
    ])
  end

  it "applies document fonts, metadata, and paragraph styles" do
    allow(renderer).to receive(:width)
    allow(renderer).to receive(:height)
    allow(renderer).to receive(:id)
    allow(renderer).to receive(:name)
    allow(renderer).to receive(:font)
    allow(renderer).to receive(:color)
    allow(renderer).to receive(:size)
    allow(renderer).to receive(:bold)
    allow(renderer).to receive(:align)
    allow(renderer).to receive(:line)
    allow(renderer).to receive(:docx_generic_metadata)
    allow(renderer).to receive(:docx).and_return(double)
    document = renderer.docx
    allow(document).to receive(:font)
    allow(document).to receive(:page_size) { |&block| renderer.instance_exec(&block) }
    allow(document).to receive(:style) { |&block| renderer.instance_exec(&block) }
    allow(renderer).to receive(:docx_generic_metadata) do
      renderer.width(11900)
      renderer.height(16840)
    end

    renderer.generic_styles

    expect(document).to have_received(:font).with(name: "Arial")
    expect(document).to have_received(:style).exactly(3).times
  end

  it "renders a header and footer with the configured images" do
    allow(renderer).to receive(:img)
    document = double
    allow(renderer).to receive(:docx).and_return(document)
    allow(document).to receive(:header) { |&block| renderer.instance_exec(&block) }
    allow(document).to receive(:footer) { |&block| renderer.instance_exec(&block) }

    expect(renderer).to receive(:img).with("vendor/images/gdec.png", width: 120, height: 50, align: :left)
    expect(renderer).to receive(:img).with("vendor/images/snai.png", width: 310, height: 85, align: :right)
    expect(renderer).to receive(:img).with("vendor/images/snaifoot.png", width: 218, height: 69)

    renderer.header
    renderer.footer
  end
end
