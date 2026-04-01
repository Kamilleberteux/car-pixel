class User < ApplicationRecord
  has_secure_password

  has_many :cars, dependent: :destroy
  has_many :interventions, through: :cars

  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true

  before_save :downcase_email

  private

  def downcase_email
    self.email = email.downcase
  end
end
