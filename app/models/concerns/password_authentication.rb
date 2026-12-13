module PasswordAuthentication
  extend ActiveSupport::Concern

  included do
    # bcrypt は先頭72バイトだけを照合するため、1文字1バイトの半角英数字・記号に限定し、上限を72文字とする。
    devise :database_authenticatable, :validatable, password_length: 6..72

    validates :password, format: { with: /\A[!-~]+\z/, message: "は半角英数字・記号で入力してください（空白は使えません）" }, allow_blank: true
  end
end
