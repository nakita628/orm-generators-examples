# The image of a machine from defineMachine() that a deployment built, and its microVM template
#
# machineId:: The id given to defineMachine(), e.g. "coding-box"
# imageReference:: Pinned by digest
# templateKey:: Key of the microVM template prebuilt from this image, set when the builder succeeds
class WorkerDeploymentMachine < ApplicationRecord
  self.table_name = "WorkerDeploymentMachine"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :machineId, presence: true, uniqueness: { scope: :deploymentId }
  validates :imageReference, presence: true

  belongs_to :deployment, class_name: "WorkerDeployment", foreign_key: "deploymentId", inverse_of: :machines
end
