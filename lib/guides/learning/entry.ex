defmodule Guides.Learning.Entry do
  use Ecto.Schema
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "learning_entries" do
    belongs_to :user, Guides.Accounts.User
    belongs_to :path, Guides.Learning.Path
    belongs_to :lesson, Guides.Learning.Lesson
    field :kind, :string
    field :text, :string
    field :answers, :map
    field :score, :integer
    field :total, :integer
    field :client_id, :string
    timestamps(type: :utc_datetime_usec)
  end
end
