package triggerdev.models

import io.github.thibaultmeyer.cuid.CUID
import org.jetbrains.exposed.v1.core.ReferenceOption
import org.jetbrains.exposed.v1.core.dao.id.IdTable
import java.time.Instant
import java.time.temporal.ChronoUnit

/** The image of a machine from defineMachine() that a deployment built, and its microVM template */
object WorkerDeploymentMachineTable : IdTable<String>("\"WorkerDeploymentMachine\"") {
    override val id = text("id").clientDefault { CUID.randomCUID1().toString() }.entityId()
    val deploymentId =
        reference(
            "deploymentId",
            WorkerDeploymentTable,
            onDelete = ReferenceOption.CASCADE,
            onUpdate = ReferenceOption.CASCADE,
            fkName = "\"WorkerDeploymentMachine_deploymentId_fkey\"",
        )

    /** The id given to defineMachine(), e.g. "coding-box" */
    val machineId = text("machineId")

    /** Pinned by digest */
    val imageReference = text("imageReference")

    /** Key of the microVM template prebuilt from this image, set when the builder succeeds */
    val templateKey = text("templateKey").nullable()
    val createdAt = pgTimestamp("createdAt", 3).databaseDefault("CURRENT_TIMESTAMP") { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    val updatedAt = pgTimestamp("updatedAt", 3).clientDefault { Instant.now().truncatedTo(ChronoUnit.MILLIS) }
    override val primaryKey = PrimaryKey(id, name = "\"WorkerDeploymentMachine_pkey\"")

    init {
        uniqueIndex("\"WorkerDeploymentMachine_deploymentId_machineId_key\"", deploymentId, machineId)
    }
}
