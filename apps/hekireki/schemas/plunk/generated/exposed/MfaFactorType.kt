package plunk.models

enum class MfaFactorType(
    val dbName: String,
) {
    TOTP("TOTP"),
    PASSKEY("PASSKEY"),
}
