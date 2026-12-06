defmodule Guides.Profiles.Profile do
  use Ecto.Schema
  import Ecto.Changeset
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "learning_profiles" do
    belongs_to :user, Guides.Accounts.User
    field :skills, {:array, :map}, default: []
    field :experience, :string, default: ""
    field :goal, :string, default: ""
    field :version, :integer, default: 1
    timestamps(type: :utc_datetime)
  end

  def changeset(profile, attrs) do
    profile
    |> cast(attrs, [:skills, :experience, :goal])
    |> validate_length(:experience, max: 3000)
    |> validate_length(:goal, max: 2000)
    |> validate_change(:skills, fn :skills, skills ->
      if length(skills) <= 40 and Enum.all?(skills, &Guides.Skills.valid_profile_skill?/1),
        do: [],
        else: [skills: "must contain valid skills and levels"]
    end)
    |> unique_constraint(:user_id)
  end
end
