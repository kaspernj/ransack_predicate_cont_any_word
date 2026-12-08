require "rails_helper"

describe RansackPredicateContAnyWord do
  let!(:user) { create :user, encrypted_password: "some password yeah this is my password", email: "test@example.com" }

  it "requires every word to match, regardless of case" do
    create :user, email: "other@example.com"

    query = User.ransack(email_cont_any_word: "@EXAMPLE.COM Test").result

    expect(query.to_a).to eq([user])
  end

  it "searches for whole sentences if quotes" do
    create :user, email: "different@example.com", encrypted_password: "some yeah this is not my password"

    query = User.ransack(encrypted_password_cont_any_word: '"yeah this is my password" password some').result

    expect(query.to_a).to eq([user])
  end

  it "allows words to match across different columns for OR conditions" do
    create :user, email: "different@example.com", encrypted_password: "unrelated"

    query = User.ransack(email_or_encrypted_password_cont_any_word: "@example.com password").result

    expect(query.to_a).to eq([user])
  end

  it "allows words to match across the searched model and an association" do
    manager = create :user, email: "Supervisor@example.com"
    employee = create :user, email: "assistant@example.com", manager: manager

    query = User.ransack(email_or_manager_email_cont_any_word: "Assistant supervisor").result

    expect(query.to_a).to eq([employee])
  end
end
