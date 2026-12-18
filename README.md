# Everkept: Personal Log

**A private, offline log of your days. No internet, no ads, no trackers.**

Everkept is a personal log for Android. Write down what you do, eat, notice and take: activities,
food and drink, how you feel, medicines, doctor visits. Then look back over any day, week or
month as one clear timeline.

Everkept started as a small protest. App stores are full of apps that have no reason to go
online but do anyway: to show ads, to run trackers, to collect what you type. Everkept is the
opposite. It **cannot** connect to the internet: the app does not even ask Android for network
access. It shows **no ads**, whether your phone is online or not. It has **no accounts** and **no
cloud**. Everything you enter stays on your phone, encrypted, and is seen only by whoever holds
that phone (and knows its PIN, if you turn the app lock on).

---

## Contents

- [Screenshots](#screenshots)
- [Features](#features)
- [Getting started](#getting-started)
  - [Option 1: install a release APK](#option-1-install-a-release-apk)
  - [Option 2: build it yourself from source](#option-2-build-it-yourself-from-source)
- [Things to know before you rely on it](#things-to-know-before-you-rely-on-it)
- [Advisory](#advisory)
- [Licence](#licence)
- [AI disclaimer](#ai-disclaimer)

---

## Screenshots

All screenshots show a made-up profile with made-up entries.

| Today | Timeline | Settings | Adding an entry |
|:---:|:---:|:---:|:---:|
| ![The Today screen, with a running Walk timer and today's entries](screenshots/home.png) | ![The timeline of one day](screenshots/timeline.png) | ![Settings](screenshots/settings.png) | ![The form for a new symptom](screenshots/form.png) |

---

## Features

### Log the things that matter to you

- **Activities:** walk, run, exercise, yoga, sleep, wake up and more, or any activity you name
  yourself.
- **Food and drink**, with a one-tap "+ Water" on the home screen.
- **Symptoms and how you feel:** in your own words, with where, how strong (1 to 10), what you
  tried, what helped, and your own extra sections (for example "Triggers" or "Mood").
- **Medicines:** courses with a daily schedule, and each dose you take.
- **Doctor visits.**
- **Notes and attachments** on any entry.

**Every field is optional.** Nothing blocks saving. An entry with only its type still says
"this happened".

### Your own names, remembered

Names you type (your own activities, symptom sections, places, people, medicine names) are
remembered and offered again in a drop-down next time. Rename or delete them under
**Settings → Manage labels**. Past entries keep the name they were saved with.

You can keep separate **profiles**, each with its own name and its own entries. For example, one
for you and one for someone you look after.

### Times the way you remember them

- An exact time, an approximate one ("~6 PM"), or just a time of day (Early morning, Morning,
  Afternoon, Evening, Night, Late night).
- **"Starting now":** start a timer for an activity or a symptom, and stop it from the app or
  from its notification. A banner on the home screen shows what is running.
- Time zones are recorded. 12-hour or 24-hour clock.

### Timeline reconstructor

Pick a start date and a length (1 day, 1 week or 1 month), tick the kinds of entries you want,
and Everkept lays them out day by day. Entries without a clock time sit at the top of their day.
Things that ran overnight show on both days. Tap any line to open the entry.

### PDF export

Turn the same window into a tidy PDF, with or without your attached photos and documents. Save
it or share it with whoever you choose. The app warns you first: a PDF you share is outside the
app's protection.

### Attachments

Add photos with your phone's own camera app (Everkept never holds the camera permission), pick
images or PDFs, or **scan a multi-page document** into a single PDF.

### Notifications and reminders

- A notification for each running timer, with a **Stop** button.
- Reminders for medicines, water (every N minutes between two times), meals, bedtime and
  exercise, on the weekdays you choose.
- **Private by default:** notifications use generic text ("Timer running", "Everkept
  reminder"), so your lock screen gives nothing away. Turn on "Show details in notifications" if you want more.
- Precise reminder timing is optional, and asked for only when you turn it on.

### Backup and restore

- Save **everything** (all profiles and entries, and attachments if you want) into one file,
  `Everkept_backup_<date>.everkept`, **encrypted with a password you choose** (Argon2id and
  AES-256-GCM).
- Keep it wherever you like: a USB drive, your computer, a cloud folder of your choice. Without
  the password the file is unreadable.
- Restore it on this phone or a new one: **Replace** everything, or **Merge** with what is
  already there. Before a merge, Everkept looks for duplicates and lets you keep both or pick a
  version, side by side.

### Privacy and security, built in

- **No internet:** the release app has no network permission at all, so Android itself keeps it
  offline. No ads, no analytics, no crash reporting, no accounts.
- **Encrypted on the phone:** the database is encrypted (SQLite3 Multiple Ciphers). Its key is
  protected by the Android Keystore and, with the app lock on, by your PIN.
- **Optional app lock:** a PIN (4 to 8 digits) plus fingerprint. It locks again after 5 minutes
  in the background. Wrong PINs bring growing wait times, and nothing is ever wiped
  automatically.
- **Screenshots are blocked by default.** The app also hides its content in the recent-apps
  view. You can turn this off in Settings.
- **Not in Google's cloud backup:** Android's automatic backup and device-to-device transfer are
  switched off for Everkept's data.
- **Recently deleted:** deleted entries wait 7 days in a bin, where you can restore them.
- **Erase all data** whenever you want, from Settings.

**Permissions** (the complete list): fingerprint unlock (`USE_BIOMETRIC`), notifications
(`POST_NOTIFICATIONS`, asked only when you first need it), exact alarms (`SCHEDULE_EXACT_ALARM`,
only if you turn on precise reminder timing), and three that need no dialog so reminders keep
working (`RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `WAKE_LOCK`). **No internet, no camera, no storage,
no location, no contacts.**

---

## Getting started

Everkept runs on **Android 10 or newer**. There is no iPhone version.

### Option 1: install a release APK

1. On your phone, open this repository's
   [**Releases** page](https://github.com/BumpiestDig10/everkept/releases/latest).
2. Under **Assets**, download the file ending in `.apk` (for example `Everkept-0.90.0.apk`).
3. *(Optional, recommended)* Check that the file is genuine. Compare its SHA-256 checksum with the
   one in the release notes:
   - Windows (PowerShell): `Get-FileHash .\Everkept-0.90.0.apk -Algorithm SHA256`
   - macOS / Linux: `shasum -a 256 Everkept-0.90.0.apk`
4. Open the downloaded file on your phone. Android will ask you to allow your browser or file
   manager to **install unknown apps**. Allow it for that app, then tap **Install**.
5. Open Everkept, read and accept the short disclaimer, and choose whether to set a PIN.

**Updating:** install the newer APK over the old one. Your entries stay.

**Test releases (v0.90 to v0.99)** are signed with a test key. The Google Play version (v1.0) will
be signed differently, so it cannot install over a test release. To move across: make a backup
in the test release, uninstall it, install Everkept from Google Play, and restore the backup.

### Option 2: build it yourself from source

#### What you need

| Tool | Where to get it |
|------|-----------------|
| Git | <https://git-scm.com/downloads> |
| Flutter SDK, **stable** channel, 3.50 or newer (comes with Dart 3.14) | <https://docs.flutter.dev/install> (install Flutter, then set up **Android** as a target platform) |
| Android Studio: it installs the Android SDK and a Java runtime | <https://developer.android.com/studio> |
| `adb`, Android's command-line tool for phones (part of the SDK's Platform-Tools) | <https://developer.android.com/tools/adb> |

After installing, run `flutter doctor` and accept the Android licences with
`flutter doctor --android-licenses`. Every **Android** line must show a green tick. The Chrome
and Visual Studio lines don't matter for this app.

On your phone, turn on **Developer options** and **USB debugging**
(<https://developer.android.com/studio/debug/dev-options>), then connect it by USB and accept
the prompt. `adb devices` (or `flutter devices`) must list it.

#### Build and install

```sh
git clone https://github.com/BumpiestDig10/everkept.git
cd everkept/app
flutter pub get
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

The first build downloads Gradle, the Android build tools and the database library. That needs
an internet connection and can take 10 minutes or more. The app you build still never goes
online.

You can also copy `app-release.apk` to the phone and open it there, as in Option 1.

**Signing:** without a signing key of your own, the release APK is signed with Flutter's
**debug key**, and the build prints a warning saying so. That is fine on your own phone, but such
an APK cannot update an official Everkept release (and the other way round). To sign with your
own key, create `app/android/key.properties` as described in Flutter's guide:
<https://docs.flutter.dev/deployment/android#sign-the-app>. Never commit that file or your
keystore.

#### For developers

```sh
cd everkept/app
flutter run              # debug build on a connected phone or emulator, with hot reload
flutter test             # the unit and widget tests
flutter analyze
```

- **Debug builds** (`flutter run`) include the internet permission, which Flutter's developer
  tools need. **Release builds do not.** Use a release build for real data.
- The app's code is in `app/lib/`, the tests in `app/test/`, and the on-device tests in
  `app/integration_test/` and `app/patrol_test/`.
- `third_party/flutter_secure_storage/` is a patched copy of the `flutter_secure_storage`
  package (BSD-3-Clause). Its changes are listed in `HJ_PATCHES.md` in that folder.

---

## Things to know before you rely on it

- **Uninstalling the app erases its data.** Make backups now and then, and keep them somewhere
  other than your phone.
- **Nobody can recover a forgotten backup password.** Not even the author.
- **If you forget your PIN** and haven't set up fingerprint unlock, the only way back in is
  **Erase all data**. Restore from a backup afterwards.
- **A PDF or file you share leaves the app's protection.** Once it is in another app, that
  app's rules apply.
- **Notification details are stored by Android** without encryption if you turn on "Show
  details in notifications". They are off by default.
- **Screen readers and accessibility apps** can still read the screen, even with screenshots
  blocked.
- **With the app lock off,** anyone holding your unlocked phone can open Everkept.

---

## Advisory

Everkept is a tool for **personal logging and habit tracking**. It is **not** a medical device.
It gives **no** medical, health or other professional advice, and it is no substitute for advice,
care or companionship from a qualified professional or the people around you.

**Everything in Everkept is entered by you.** Nothing is recorded automatically: no sensors, no
step counting, no data from other apps. What you see in the timeline, in reminders and in a PDF
is only as complete and correct as the entries you made. A missing entry means nothing was
written down, not that nothing happened. Check what you share before anyone relies on it.

---

## Licence

Everkept is free software, released under the **GNU General Public License v3.0**. See
[`LICENSE`](LICENSE). You may use, study, change and share it. If you distribute a changed
version, you must share its full source code under the same licence.

The open-source licences of the libraries and fonts Everkept uses are listed in the app under
**More → About → Open-source licences**.

---

## AI disclaimer

Everkept was built with intensive use of **Claude Code**, Anthropic's AI coding assistant. It
wrote most of the code and tests from a written specification. The author made the product
decisions, tested the app on a real phone, and committed every change.
