# KestrelHome prototype

A deliberately small API 10 launcher prototype. It uses platform widgets and public intents, with no third-party libraries or network access.

## Current limitations

- The clock is a snapshot taken when the activity is created; periodic refresh and date/time broadcasts are not implemented yet.
- Contacts, messaging and alarm intent resolution varies by Android build. Missing handlers display a short message.
- This is not yet integrated into a ROM product makefile or tested on an emulator/device.
- No permissions are requested.

This prototype is a starting point for the Kestrel interface, not a finished launcher.
