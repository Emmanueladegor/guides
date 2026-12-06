defmodule Guides.Learning.Path do
  use Ecto.Schema
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "learning_paths" do
    belongs_to :user, Guides.Accounts.User
    field :title, :string
    field :goal, :string
    field :source, :string
    field :selected, :boolean, default: false
    field :active_version, :integer
    field :revision, :integer, default: 0
    field :last_step_key, :string
    timestamps(type: :utc_datetime)
  end
end
