# AyaIlmu: internal TestFlight on Xcode Cloud

The Account Holder creates the first workflow in Xcode using **Integrate → Create Workflow**.
Select the **AyaIlmu iOS** app (not AyaIlmuCore), the team that owns
`id.petalytix.ayailmu.ios`, and the existing AyaIlmu App Store Connect record.
Authorize only `umarfadhil/ayailmu` when approving GitHub repository access.

For the first run, select the shared **AyaIlmu** scheme, an iOS **Archive** action
with **TestFlight (Internal Testing Only)** distribution, and the branch
containing this script. Use a manual run or restrict branch triggers to the
intended release branch. Add the internal testers group as a TestFlight
post-action only after confirming its membership. Do not submit to App Review.
Prefer Xcode 27.1 if available, which is the locally verified toolchain; if not,
validate the Kotlin/Native build against the available Xcode image on the first run.

The pre-build script constructs the static Kotlin framework from checked-in
sources; it doesn't use a prebuilt binary or a developer's local caches. Leave
the AyaIlmu account-related build settings at the account-free Release defaults.
Keep the bundle ID unchanged. If Xcode needs a release signing team set in the
project, the owner should set it on this branch with automatic signing and commit
that project change. Never commit certificates, private keys, or provisioning files.
