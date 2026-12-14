# frozen_string_literal: true

require "rails_helper"

describe IncomingMessagePrototype do
  let(:server) { create(:server) }
  let(:route) { create(:route, server: server) }
  let(:attributes) do
    {
      "from" => "Sender <sender@example.com>",
      "to" => "#{route.name}@#{route.domain.name}",
      "subject" => "Test Message",
      "plain_body" => "A plain body!"
    }
  end

  it "creates a message for the route" do
    prototype = described_class.new(server, "127.0.0.1", "TestSuite", attributes)
    result = prototype.create_messages
    expect(result[route.description][:id]).to be_a Integer
  end

  it "ignores attributes which are not part of a message" do
    extra_attributes = {
      "raw_message" => "From: someone@else.example\r\nSubject: Forged\r\n\r\nForged",
      "server" => "not a server",
      "route" => "not a route"
    }
    prototype = described_class.new(server, "127.0.0.1", "TestSuite", attributes.merge(extra_attributes))
    expect(prototype.valid?).to be true
    expect(prototype.raw_message).to include "Subject: Test Message"
    expect(prototype.raw_message).to_not include "Forged"
  end
end
