# Meetings

Hallwood's menu bar app for booking artist calls: both time zones, everyone's
Outlook free/busy, a Zoom meeting and the Outlook event in one click.

## Install

Someone on the team sends you a one-line invite (Settings > Invite a teammate).
Open **Terminal** (press ⌘ Space, type "Terminal", press Return), paste the
line, and press Return. Meetings appears in your menu bar; sign in to Outlook
and Zoom when it asks.

Without an invite:

```
curl -fsSL https://raw.githubusercontent.com/plantrock1/meetings-app/main/install.sh | bash
```

## Update

Settings > Update in the app, or `meetings update`. Updates replace the app only;
your settings, groups and sign-ins (in `~/Library/Application Support/Meetings`)
are kept.

## Command

`meetings start | stop | restart | status | update | logs | version`

This repo holds only the installer and the ready-built app (in Releases).
