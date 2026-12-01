package triggerdev.models

import org.jetbrains.exposed.v1.core.dao.id.EntityID
import org.jetbrains.exposed.v1.dao.Entity
import org.jetbrains.exposed.v1.dao.EntityBatchUpdate
import org.jetbrains.exposed.v1.dao.EntityClass
import java.time.Instant
import java.time.temporal.ChronoUnit

/** The image of a machine from defineMachine() that a deployment built, and its microVM template */
class WorkerDeploymentMachineEntity(
    id: EntityID<String>,
) : Entity<String>(id) {
    companion object : EntityClass<String, WorkerDeploymentMachineEntity>(WorkerDeploymentMachineTable)

    var deployment by WorkerDeploymentEntity referencedOn WorkerDeploymentMachineTable.deploymentId
    var deploymentId by WorkerDeploymentMachineTable.deploymentId

    /** The id given to defineMachine(), e.g. "coding-box" */
    var machineId by WorkerDeploymentMachineTable.machineId

    /** Pinned by digest */
    var imageReference by WorkerDeploymentMachineTable.imageReference

    /** Key of the microVM template prebuilt from this image, set when the builder succeeds */
    var templateKey by WorkerDeploymentMachineTable.templateKey
    var createdAt by WorkerDeploymentMachineTable.createdAt
    var updatedAt by WorkerDeploymentMachineTable.updatedAt

    override fun flush(batch: EntityBatchUpdate?): Boolean {
        if (writeValues.isNotEmpty()) {
            if (!isWritten(WorkerDeploymentMachineTable.updatedAt)) {
                updatedAt = Instant.now().truncatedTo(ChronoUnit.MILLIS)
            }
        }
        return super.flush(batch)
    }
}
