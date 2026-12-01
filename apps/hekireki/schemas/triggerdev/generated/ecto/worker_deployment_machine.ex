defmodule Trigger.WorkerDeploymentMachine do
  @moduledoc """
  The image of a machine from defineMachine() that a deployment built, and its microVM template
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          machine_id: String.t(),
          image_reference: String.t(),
          template_key: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          deployment: Trigger.WorkerDeployment.t() | nil
        }

  schema "WorkerDeploymentMachine" do
    field(:id, :string, primary_key: true)
    # The id given to defineMachine(), e.g. "coding-box"
    field(:machine_id, :string, source: :machineId)
    # Pinned by digest
    field(:image_reference, :string, source: :imageReference)
    # Key of the microVM template prebuilt from this image, set when the builder succeeds
    field(:template_key, :string, source: :templateKey)
    field(:deployment_id, :string, source: :deploymentId)
    belongs_to(:deployment, Trigger.WorkerDeployment, foreign_key: :deployment_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end