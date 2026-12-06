defmodule Guides.Learning.PathVersion do
  use Ecto.Schema
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "path_versions" do
    belongs_to :path, Guides.Learning.Path
    field :number, :integer
    field :steps, {:array, :map}
    timestamps(type: :utc_datetime)
  end
end
