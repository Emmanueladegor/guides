defmodule Guides.Learning.Lesson do
  use Ecto.Schema
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "learning_lessons" do
    belongs_to :user, Guides.Accounts.User
    belongs_to :path, Guides.Learning.Path
    field :step_key, :string
    field :fingerprint, :string
    field :content, :map
    field :quiz_key, :map
    timestamps(type: :utc_datetime_usec)
  end
end
