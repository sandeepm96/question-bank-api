json.extract! answer, :id, :text, :question_id, :author_id, :created_at, :updated_at
json.author do
  json.id answer.author_id.to_s
  json.email answer.author.email
  json.name answer.author.name
end
