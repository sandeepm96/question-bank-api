json.extract! question, :id, :title, :desc, :author_id, :created_at, :updated_at
json.author do
  json.id question.author_id.to_s
  json.email question.author.email
  json.name question.author.name
end