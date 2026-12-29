# omi-local reinstall plan

Machine-drafted plan for the confirmed `omi-local` requirements.

The app must reinstall without losing unsynced recordings. It must default to Custom Live transcription on `primary`, Threadripper summaries, Auto-Sync, and Always retention. The local cloud backend URL must be editable in app settings. Backend settings must apply after reinstall or login.

1. Implement omi-local app defaults and a runtime local cloud backend URL setting.
2. Sync the confirmed transcription settings to the existing backend preference contract.
3. Preserve unsynced WAL and audio in persistent phone storage across app deletion and reinstall.
4. Implement the confirmed policy: Auto-Sync deletes uploaded local audio after cloud confirmation while unsynced audio remains across reinstall.
5. Run focused tests and preflight, build the dev-release APK, and place it in `pcloud/backups/apks`.

Resolved decision: when Always retention and Auto-Sync are both on, uploaded audio is deleted after cloud confirmation.
