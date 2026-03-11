class Question
  include Mongoid::Document
  include Mongoid::Timestamps

  field :title, type: String
  field :desc, type: String
  # field :published_at, type: Time

  belongs_to :author, class_name: "User", inverse_of: nil, optional: false

  validates :title, presence: true
end

