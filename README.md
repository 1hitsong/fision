# Fision

## A Roku screensaver that shows photos loaded from your Jellyfin server

For the screensaver to load images, you must first go to screensaver settings and enter your server address and your login credentials.

Enter your password last. The password is never saved, so it attempts login immediately after you enter the value.

If you ever change your server or user accout values, you must enter your password again to re-authenticate with the server.

## Sideloading
Sideloading is a little different than the Jellyfin for Roku client. 

You can use the standard debug in VSCodium to push it to your device, but after ~10 seconds or so press the stop button. Screensavers run on a different telnet port, so the debug will eventually fail to connect and timeout.

Then just follow the read me instructions above setup.
