require "rails_helper"

RSpec.describe "PWA", type: :request do
  it "serves a branded manifest" do
    get pwa_manifest_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('"name": "Linen & Clay"')
    expect(response.body).not_to include("BedsheetsStore")
  end

  it "serves the service worker" do
    get pwa_service_worker_path
    expect(response).to have_http_status(:ok)
  end

  it "links the manifest from the layout" do
    get root_path
    expect(response.body).to include(pwa_manifest_path)
  end
end
