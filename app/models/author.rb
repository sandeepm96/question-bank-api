class Author
    include Mongoid::Document
    include Mongoid::Timestamps

    field :name, type: String
    field :designation, type: String
    field :team, type: String

    belongs_to :user, class_name: "User", inverse_of: nil, optional: false

    validates :name, presence: true
end
  