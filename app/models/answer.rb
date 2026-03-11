class Answer
    include Mongoid::Document
    include Mongoid::Timestamps

    field :text, type: String
    # field :published_at, type: Time

    belongs_to :question, class_name: "Question", inverse_of: nil, optional: false
    belongs_to :author, class_name: "User", inverse_of: nil, optional: false

    validates :text, presence: true
end