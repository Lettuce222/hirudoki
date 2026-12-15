require "rails_helper"

RSpec.describe RegistrationInvitation, type: :model do
  let(:address) { "hana@example.org" }
  let(:details) { attributes_for(:user).except(:email) }

  let(:reference_time) { Time.zone.local(2028, 2, 29, 9, 0) }

  before { travel_to(reference_time) }

  it "メールアドレスが不正なら招待を作らず入力エラーを返す" do
    registration_invitation = described_class.deliver_to("invalid")

    expect(registration_invitation.errors.of_kind?(:email, :invalid)).to be(true)
    expect(described_class.exists?(email: "invalid")).to be(false)
  end

  it "再送間隔が過ぎるまでは同じアドレスにメールを追加送信しない" do
    token = described_class.deliver_to(" HANA@example.org ").signed_link
    travel 59.seconds

    expect { described_class.deliver_to(address) }.not_to change { ActionMailer::Base.deliveries.size }
    expect(described_class.from_link(token)).to be_present
  end

  it "再送すると古いリンクは使えず、新しいリンクで一度だけ登録できる" do
    first = described_class.deliver_to(address).signed_link
    travel 60.seconds
    last = described_class.deliver_to(address).signed_link
    expect(described_class.from_link(first)).to be_nil
    user = described_class.register!(last, details)
    expect(user).to be_persisted
    expect(user.valid_password?(details.fetch(:password))).to be(true)
    expect(described_class.from_link(last)).to be_nil
  end

  it "初回の発行・最終送信・登録の日時を利用者に紐づけて残す" do
    registration_invitation = described_class.deliver_to(address)
    issued_at = registration_invitation.created_at
    expect(registration_invitation.sent_at).to eq(reference_time)
    travel 2.minutes
    token = described_class.deliver_to(address).signed_link
    sent_at = reference_time + 2.minutes
    travel 5.minutes
    user = described_class.register!(token, details)

    registration_invitation.reload
    expect(registration_invitation.created_at).to eq(issued_at)
    expect(registration_invitation.sent_at).to eq(sent_at)
    expect(registration_invitation.user).to eq(user)
    expect(user.created_at).to eq(sent_at + 5.minutes)
  end

  it "登録後のリンク再利用を拒否し、再申請しても送信日時を更新しない" do
    registration_invitation = described_class.deliver_to(address)
    token = registration_invitation.signed_link
    described_class.register!(token, details)
    travel 2.minutes

    expect { described_class.register!(token, details) }.to raise_error(ActiveRecord::RecordNotFound)
    expect { described_class.deliver_to(address) }.not_to change { registration_invitation.reload.sent_at }
  end

  it "登録済みのアドレスへの再申請ではメールを送らず招待も作らない" do
    create(:user, email: address)
    expect { described_class.deliver_to(address.upcase) }.not_to change { ActionMailer::Base.deliveries.size }
    expect(described_class.exists?(email: address)).to be(false)
  end

  it "古いフォームを送信しても再送後のリンクを消費しない" do
    registration_invitation = described_class.deliver_to(address)
    old_link = registration_invitation.signed_link
    travel 1.minute
    new_link = described_class.deliver_to(address).signed_link
    expect { described_class.register!(old_link, details) }.to raise_error(ActiveRecord::RecordNotFound)
    expect(described_class.from_link(new_link)).to be_present
  end

  it "送信から30分経過するとリンクが失効する" do
    token = described_class.deliver_to(address).signed_link
    travel 30.minutes + 1.second
    expect(described_class.from_link(token)).to be_nil
  end

  it "招待の保存中に起きたタイムアウトは送信エラーに変換しない" do
    allow(described_class).to receive(:insert_all).and_raise(Timeout::Error)

    expect { described_class.deliver_to(address) }.to raise_error(Timeout::Error)
  end

  it "初回の送信に失敗したら招待を保存せず送信エラーを返す" do
    allow(RegistrationMailer).to receive(:confirmation).and_raise(SocketError)

    registration_invitation = described_class.deliver_to(address)

    expect(registration_invitation.errors.of_kind?(:base, :delivery_failed)).to be(true)
    expect(described_class.exists?(email: address)).to be(false)
  end

  it "再送できなかった場合は以前に受け取ったリンクを使える" do
    token = described_class.deliver_to(address).signed_link
    travel 1.minute
    allow(RegistrationMailer).to receive(:confirmation).and_raise(Net::ReadTimeout)
    registration_invitation = described_class.deliver_to(address)

    expect(registration_invitation.errors.of_kind?(:base, :delivery_failed)).to be(true)
    expect(described_class.from_link(token)).to be_present
  end
end
