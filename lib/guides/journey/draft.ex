defmodule Guides.Journey.Draft do
  use Ecto.Schema
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "journey_drafts" do
    belongs_to :user, Guides.Accounts.User
    field :data, :map, default: %{}
    field :stage, :integer, default: 0
    field :version, :integer, default: 1
    field :path_id, :binary_id
    timestamps(type: :utc_datetime)
  end
end
