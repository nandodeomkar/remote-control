---
date: "2026-12-01 21:00"
promoted: false
---

# Releasing from this PC — what's set up, and the gotchas

Release 1.8.0 (stable: Phase 14 raised trackpad + true-neutral palette) was cut from this PC on 2026-12-01 with `tools/release.ps1`. What a future session needs to know:

- **Signing.** `app/remote_control/android/key.properties` exists locally (gitignored; holds the keystore password in plain text — delete it after releasing if preferred). Keystore `C:/Users/omkar/keys/remotecontrol-release.jks` (PKCS12: one password, alias `upload`); signer SHA-256 digest `957e5a25d908d9de6d12fe427cb2ef5e91e9994a91b8643e9e31c8b919050d23`, the same as every earlier release. Java keeps trailing spaces in `.properties` values: a stray space after the password broke the first 1.8.0 build ("keystore password was incorrect").
- **GitHub logins.** `gh` holds two accounts and the active one, **TokenizerHQ, cannot push to either repo**. For a release: `gh auth switch --hostname github.com --user nandodeomkar`, run it, then switch back to TokenizerHQ. Git Credential Manager also stores both accounts and would ask which to use; for a non-interactive push pin it per process: `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=credential.username GIT_CONFIG_VALUE_0=nandodeomkar GCM_INTERACTIVE=never` (PowerShell: the same names as `$env:` variables).
- **Git identity.** Set repo-local (name and email copied from the existing commits); this PC has no global git identity.
- **Toolchain.** Flutter 3.44.5 at `C:\dev\flutter`; Android SDK build-tools 37.0.0 (`apksigner`, `aapt2`) under `%LOCALAPPDATA%\Android\Sdk`; `keytool` in `C:\Program Files\Android\Android Studio\jbr\bin`; Inno Setup per-user under `%LOCALAPPDATA%\Programs\Inno Setup 6`. Run `release.ps1 -DryRun` first; a cold release build took ~13 min.
- **Verify after publishing.** Anonymous `releases/latest` on the mirror → the new tag; `apksigner verify --print-certs` digest == the one above; published asset sha256 == the local `dist/` hash.
