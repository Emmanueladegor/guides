defmodule Guides.StudyPreferences.Preference do
  use Ecto.Schema
  import Ecto.Changeset
  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "study_preferences" do
    belongs_to :user, Guides.Accounts.User
    field :session_minutes, :integer
    field :days_per_week, :integer
    field :version, :integer, default: 1
    timestamps(type: :utc_datetime)
  end

  def changeset(preference, attrs) do
    preference
    |> cast(attrs, [:session_minutes, :days_per_week])
    |> validate_required([:session_minutes, :days_per_week])
    |> validate_number(:session_minutes, greater_than_or_equal_to: 5, less_than_or_equal_to: 180)
    |> validate_number(:days_per_week, greater_than_or_equal_to: 1, less_than_or_equal_to: 7)
    |> unique_constraint(:user_id)
  end
end
