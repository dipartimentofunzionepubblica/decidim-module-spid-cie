require "base64"
require "onelogin/ruby-saml"
require "rexml/document"
require_relative "../../../../lib/decidim/spid_cie/response"

RSpec.describe Decidim::SpidCie::Response, "#check_authn_context_class_ref" do

  l1 = "https://www.spid.gov.it/SpidL1"
  l2 = "https://www.spid.gov.it/SpidL2"
  l3 = "https://www.spid.gov.it/SpidL3"
  unknown = "https://example.org/unknown"

  # Ogni riga contiene il contesto richiesto, quello ricevuto e l'esito atteso.
  [
    [l1, l1, true],  [l1, l2, true],  [l1, l3, true],
    [l2, l1, false], [l2, l2, true],  [l2, l3, true],
    [l3, l1, false], [l3, l2, false], [l3, l3, true],
    [l2, nil, false], [nil, l2, false],
    [l2, unknown, false], [unknown, l2, false],
    [l2, "", false], ["", l2, false],
    [l2, "https://www.spid.gov.it/SpidL0", false],
    [l2, "https://www.spid.gov.it/SpidL4", false],
    [l2, "https://www.spid.gov.it/SpidL20", false],
    [l2, "https://www.spid.gov.it/Spid2", false],
    [l2, "https://www.spid.gov.it/SpidL2extra", false],
    ["https://www.spid.gov.it/SpidL20", l2, false]
  ].each do |required, received, expected|
    it "returns #{expected} for required=#{required.inspect}, received=#{received.inspect}" do
      xml = REXML::Document.new(<<~XML)
        <p:Response xmlns:p="urn:oasis:names:tc:SAML:2.0:protocol"
                    xmlns:a="urn:oasis:names:tc:SAML:2.0:assertion"
                    ID="_response" Version="2.0">
          <a:Assertion ID="_assertion">
            <a:AuthnStatement>
              <a:AuthnContext/>
            </a:AuthnStatement>
          </a:Assertion>
        </p:Response>
      XML

      context = xml.root.elements["a:Assertion/a:AuthnStatement/a:AuthnContext"]
      context.add_element("a:AuthnContextClassRef").text = received if received

      settings = OneLogin::RubySaml::Settings.new
      settings.authn_context = required
      response = described_class.new(Base64.strict_encode64(xml.to_s), { settings: settings }, {})

      if expected
        expect(response).not_to receive(:append_error)
      else
        expect(response).to receive(:append_error)
          .with("Assertion AuthContextClassRef non sufficiente")
      end

      expect(response.send(:check_authn_context_class_ref)).to eq(expected)
    end
  end
end
