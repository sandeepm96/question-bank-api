class User
  include Mongoid::Document
  include Devise::JWT::RevocationStrategies::JTIMatcher

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :jwt_authenticatable,
         jwt_revocation_strategy: self

  ## Database authenticatable
  field :email,              type: String
  field :encrypted_password, type: String, default: ""
  field :jti, type: String

  ## Recoverable
  field :reset_password_token,   type: String
  field :reset_password_sent_at, type: Time

  ## Rememberable
  field :remember_created_at, type: Time

  field :name, type: String
  field :designation, type: String
  field :team, type: String

  ## Trackable
  # field :sign_in_count,      type: Integer, default: 0
  # field :current_sign_in_at, type: Time
  # field :last_sign_in_at,    type: Time
  # field :current_sign_in_ip, type: String
  # field :last_sign_in_ip,    type: String

  ## Confirmable
  # field :confirmation_token,   type: String
  # field :confirmed_at,         type: Time
  # field :confirmation_sent_at, type: Time
  # field :unconfirmed_email,    type: String # Only if using reconfirmable

  ## Lockable
  # field :failed_attempts, type: Integer, default: 0 # Only if lock strategy is :failed_attempts
  # field :unlock_token,    type: String # Only if unlock strategy is :email or :both
  # field :locked_at,       type: Time
  include Mongoid::Timestamps

  validates :email, presence: true

  before_create do
    self.jti ||= SecureRandom.uuid
  end

  class << self
    # devise-jwt expects ActiveRecord-like APIs; provide equivalents for Mongoid.
    def primary_key
      :id
    end

    def find_for_jwt_authentication(sub)
      where(id: sub).first
    end

    # Override JTIMatcher to be Mongoid-compatible (no update_column).
    def jwt_revoked?(payload, user)
      payload["jti"] != user.jti
    end

    def revoke_jwt(_payload, user)
      user.set(jti: SecureRandom.uuid)
    end
  end
end
