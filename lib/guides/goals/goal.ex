defmodule Guides.Goals.Goal do
  use Ecto.Schema
  import Ecto.Changeset
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "learning_goals" do
    belongs_to :user, Guides.Accounts.User
    belongs_to :path, Guides.Learning.Path
    field :kind, :string
    field :title, :string
    field :requirements, {:array, :map}, default: []
    field :version, :integer, default: 1
    timestamps(type: :utc_datetime_usec)
  end

  def changeset(goal, attrs) do
    goal
    |> cast(attrs, [:kind, :title, :requirements])
    |> validate_required([:kind, :title])
    |> validate_inclusion(:kind, ["role", "project", "stack"])
    |> validate_length(:title, min: 3, max: 500)
    |> validate_change(:requirements, fn _, requirements ->
      if length(requirements) <= 40 and
           Enum.all?(requirements, &Guides.Goals.valid_requirement?/1) and
           length(Enum.uniq_by(requirements, &String.downcase(&1["name"]))) ==
             length(requirements),
         do: [],
         else: [
           requirements: "Use unique valid skills, levels, estimates and completion criteria"
         ]
    end)
  end
end
