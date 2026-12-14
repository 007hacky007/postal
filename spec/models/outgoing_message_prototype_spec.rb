# frozen_string_literal: true

require "rails_helper"

describe OutgoingMessagePrototype do
  let(:server) { create(:server) }
  it "should create a new message" do
    domain = create(:domain, owner: server)
    prototype = OutgoingMessagePrototype.new(server, "127.0.0.1", "TestSuite", {
      from: "test@#{domain.name}",
      to: "test@example.com",
      subject: "Test Message",
      plain_body: "A plain body!"
    })

    expect(prototype.valid?).to be true
    message = prototype.create_message("test@example.com")
    expect(message).to be_a Hash
    expect(message[:id]).to be_a Integer
    expect(message[:token]).to be_a String
  end

  context "when given attributes which are not part of a message" do
    let(:domain) { create(:domain, owner: server) }
    subject(:prototype) do
      OutgoingMessagePrototype.new(server, "127.0.0.1", "TestSuite", {
        "from" => "test@#{domain.name}",
        "to" => "test@example.com",
        "subject" => "Test Message",
        "plain_body" => "A plain body!",
        "raw_message" => "From: someone@not-my-domain.example\r\nSubject: Forged\r\n\r\nForged",
        "message_id" => "forged@example.com",
        "server" => "not a server",
        "domain" => "not a domain"
      })
    end

    it "builds the message from the message attributes alone" do
      expect(prototype.valid?).to be true
      expect(prototype.raw_message).to include "From: test@#{domain.name}"
      expect(prototype.raw_message).to_not include "Forged"
      expect(prototype.message_id).to_not eq "forged@example.com"
    end

    it "sends the message using the domain of the from address" do
      prototype.create_message("test@example.com")
      message = server.message_db.messages(order: "id", direction: "desc", limit: 1).first
      expect(message.domain_id).to eq domain.id
      expect(message.headers["from"]).to eq ["test@#{domain.name}"]
    end
  end
end
