# Changelog

## Unreleased

- **Stronger protection for a stolen vault file.** The master password is now stretched with scrypt at N=2^17 (the OWASP minimum, ~128 MiB per unlock) instead of 2^15, so guessing it from a copied vault file costs about 4 times more. Older vaults still open, and each is upgraded the next time it's saved, on the PC and the phone.
- **Saving on the phone no longer pauses the app.** The phone used to re-run scrypt (slow on purpose) after every edit; now it does that once when you unlock and keeps the key until you lock.

## 0.8.0 (6 October 2026)

- **Several vaults** (Windows and Android), such as Work, Home and Others, each a separate encrypted file with its own master password (it can be the same as another's), its own files, backups and reminders. Choose one on the lock screen, or **New vault…**; rename or delete them in Settings › Vaults (menu › Vaults on the phone). Deleting one asks for its exact name and its master password.
- **Unlock the PC with your phone.** The PC's lock screen has **Unlock with my phone**: scan its code from the phone's **Sync with PC** and confirm, and the phone sends that vault's master password over the code's one-time encrypted link. It only does that when it's the same vault as the one open on the phone; otherwise (or when the passwords differ) it offers to create the phone's vault on the PC instead, leaving the PC's own vault as it is. If the two copies differ, it asks whether to sync now.
- **A sync never mixes two vaults.** Each vault gets an id at its first sync; if the phone and PC have different vaults open, the sync stops, with **Sync anyway** to merge them on purpose.
- **Choose what to sync.** Sync everything (the default) or **Choose what to sync…** for this time only; and **Keep on this PC/phone only** for entries that should never sync.
- **Select several entries** (right-click or long-press, then tick) to delete them at once, keep them on this device or let them sync again. Deleting asks first and offers **Undo**.
- **Download documents** as PDF, Word, PNG or JPEG, and scans get a **scanned look** (clean white paper, sharp text) or black and white; ID cards print at their real size, two to a page.
- **A copy of a vault** (Settings › A copy of this vault; menu › Vaults on the phone): **encrypted** (opens only with its master password; add it back on either device with **Add a vault from a copy…**) or **readable** (entries, a logins.csv other password managers import, and the files), behind a warning and the master password.
- **Uninstalling on Windows asks** whether to keep your vaults (they stay encrypted; it shows where), save a copy first, or delete them too. On Android, uninstalling deletes the app's vaults; Android may offer to keep the app's data, and the Vaults page says so and offers a copy.
- A padlock on the logo.

## 0.7.0 (6 October 2026)

- **No Google components any more** (phone). Google's ML Kit text reader, its document scanner and the ML Kit QR reader sent Google usage statistics (device and app information, performance data; never images or text). They're replaced by open-source parts that run on the phone and send nothing: Tesseract reads the text (and now Arabic too), zxing-cpp reads QR codes, and **Scan document** is MyVault's own: your camera app takes the photo (with its own flash), then MyVault finds the card's edges, you adjust the corners, and it's straightened. The app is 7 MB smaller.
- **Scan several pages in one go:** after each page, **Add another page** or **Done**.
- **Removing a photo or file asks first** (phone and Windows), and it only leaves the entry when you save; until then **Put it back** undoes it.
- The microphone and storage permissions that the new camera and gallery libraries bring are left out: MyVault never asks for them.
- An email address must be complete (`name@gmail.com`, not `name@gmail`) before an entry can be saved.
- **Security fixes:**
  - Windows: only MyVault's own page can open in its window. pywebview hands every page in the window the vault's API, so a link or file dropped onto the window could have opened a page able to read an unlocked vault. Dropping is now switched off and any other navigation is cancelled.
  - Deleting an entry now removes everything in it. Before, the deletion marker that sync passes around kept the entry's name, notes (a secure note's text), username, email and extra fields; such markers are cleaned when the vault is next opened.
- Fixed: when a save was refused (no name, a bad email), the unsaved edit could still reach the vault with the next save. Now nothing changes until the save goes through.
- Reading the `<<<` lines got sturdier: when the reader adds or drops one character, the zone's last check digit picks the right fix.
- **Fingerprint unlock** (Android 10+). Offered once after you unlock with the password, and switchable under menu › Auto-lock. The master password is kept encrypted by an Android Keystore key that only a strong fingerprint or face opens; it's switched off when fingerprints change or you change the master password. Also works for "Fill with MyVault" in other apps.
- **2FA codes** (Windows and Android). A login can keep its two-factor secret (the setup key or `otpauth://` link; on the phone, scan the site's QR code) and shows the current code, counting down, ready to copy.
- **Password history.** Changing a login's password keeps the old one under **Previous passwords** (the last 10), whether you changed it in MyVault, the browser extension or Android autofill.
- **Password health** (Settings sidebar on Windows, menu on the phone): weak and reused passwords, and an optional **leaked-password check** with Have I Been Pwned that sends only the first 5 characters of each password's SHA-1 hash. See PRIVACY.md.
- **Files on any entry,** not only documents: a login's recovery codes, an SSH key's notes and so on, encrypted the same way.
- Windows: **Import passwords** from a CSV export (Chrome, Edge, Firefox, Bitwarden, LastPass, 1Password, KeePass and others); logins you already have are skipped, and it reminds you to delete the CSV.
- Windows: **daily backups** of the encrypted vault file, kept for 14 days, with **Restore** to bring back deleted entries (Settings › Automatic backups).
- Store builds: the phone has a Google Play flavour and the PC a Microsoft Store switch, which leave out the self-updater (the store does the updates).
- Tests run on GitHub for every push (Windows app and phone app), including the shared document and 2FA cases.
- Fixed: restoring a paper backup could show a stray "0" in its summary.

## 0.6.2 (6 October 2026)

- **A box stays empty rather than wrong.** Details read from a document are checked before they're filled in: a name has to look like a name (the label "Name" read next to it is removed), a card's title is never taken for a nationality or an address, and invisible text-direction marks are removed.
- **Nationality and sex are lists** (Windows and Android): sex is Male or Female, and nationality is chosen from a list of countries, in English or Arabic. Nationalities read from a document ("Jordanian", "أردنية", "JOR") are matched to the list, and anything not on it is left empty. A nationality typed before this version is kept.
- **ID cards: the ID number, not the card's serial.** The national number is read from the machine-readable zone or the card's front, and the number printed by the chip goes in a separate **Card number** box.
- **Windows reads Arabic in the right order.** Its Arabic reader gave words back to front ("مقيم هوية بطاقة"); now they come out as written, and English is read by the English reader.
- **Check what was read.** Boxes filled in from a scan are highlighted until you change them, with a warning to check each against the document before saving.
- Phone: **Use the camera** next to Scan document (your camera app, with its own flash), and tips for the scanner's flash and its "No filter" choice when a photo is too dark or too bright.

## 0.6.1 (6 October 2026)

- **Phone: scan documents like a scanner app.** "Scan document" finds the page's edges live, lets you drag the corners, straightens and cleans it, and takes several pages in one go (a card's front and back). It uses Google's on-device document scanner (from Google Play services); without it, the plain camera is used.
- **Fields that fit the document.** Each type shows its own fields: a passport has nationality, date of birth, place of birth and sex; a car registration has owner, plate, make and model and chassis number; a rental contract has landlord, tenant, address, rent and start and end dates; and so on. Anything filled in stays visible even if you change the type.
- **Reads more, and more carefully.** Details are read from all of a document's files together (front and back). Dates follow the order birth → issue → expiry, so a birth date is never taken for an expiry date. It also finds the address, phone, email, nationality, sex, place of birth, plate and chassis number, and an ID's number even when its label is in Arabic. An ID card is no longer mistaken for a residence permit.
- **Windows reminders** are now checked right after you save (not only every half hour), and Settings › Documents has **Send a test notification**. So does the phone (menu › Documents).
- The Windows app and the phone read documents by exactly the same rules, checked by shared tests.

## 0.6.0 (5 October 2026)

- **Personal documents** (Windows and Android): passports, ID cards, residence permits, visas, driving licences, car registrations, rental contracts, insurance and more.
  - Keep the details (type, name on the document, number, issued by, issue and expiry dates) and photos or PDFs of it, all encrypted. Each file has its own key, kept inside the vault.
  - **Reads the details for you, on your device:** from the machine-readable zone of passports and ID cards (checked with its check digits), or from dates labelled "expiry", "valid until", "تاريخ الانتهاء"… Windows uses its built-in text reader; the phone uses Google's on-device one, built into the app. Nothing is sent anywhere. You check the details before saving, and can always type them yourself.
  - **Reminders before a document expires:** choose any mix of 1 day, 3 days, 1 week, 2 weeks, 1 month, 2, 3 or 6 months, 1 year or your own number of days, plus the day itself. Notifications say only the type or a name you choose ("Passport expires in 1 month"), never numbers or names. They work while MyVault is locked or closed, and on the phone after a restart.
  - **Expiring soon** on the home screen, and each document's expiry in the list.
  - **Save a copy** of a file, after a warning that the copy isn't encrypted.
  - **Sync:** document details always sync. The files sync too unless you switch that off on a device (Settings › Documents on Windows, menu › Documents on the phone). Both devices need 0.6.0 for files to sync.
- Arabic for everything new.

## 0.5.4 (3 October 2026)

- **Arabic (العربية).** The Windows app, the phone app, the browser extension and the installer now come in English and Arabic, right to left in Arabic. They follow your system language, or you can choose in Settings (Windows) or the menu (phone). Your entries are never translated, and passwords always read left to right.
- **A saved password can't be replaced by accident** (Windows and Android). When you edit a login, its password is read-only, and Generate (and Paste on the phone) only appear while the box is empty. **Change password** first warns you, then lets you type a new one or generate one, and **Keep the old password** puts the saved one back until you save.
- Windows: the Sync page no longer shows a stray "undefined" above the button.
- **Go back to the previous version** (Windows, Settings › Updates): reinstalls the stable release before yours, after checking its signature and copying your vault. The phone's Updates page explains how to go back on Android.
- Windows: installing an update now really closes MyVault first. Since 0.5.3, closing only hid it in the tray, which could leave its files in use.
- Windows: the installer now removes phone APKs bundled by earlier versions, so the MyVault program's `packages` folder holds only the APK that matches the PC app.
- README: screenshots.

## 0.5.3 (3 October 2026)

- **Windows: runs in the background.** The X button now hides MyVault to the notification area by the clock instead of quitting, so browser fill keeps working without a taskbar button. Click the icon to open it; right-click it to lock or quit. Start with Windows now starts it there.

## 0.5.2 (3 October 2026)

- **Android: autofill in other apps.** Turn MyVault on as Android's autofill service (menu › Autofill in other apps). It fills logins in apps and Chrome after you unlock, and saves new sign-ins you allow ("Save to MyVault?").
- **Windows: "Type into app".** Types a login's username and password into the program behind MyVault, for desktop apps that browsers can't reach.
- **Browser extension:** when you accept a suggested password while signing up, the account is saved automatically.
- **Auto-lock timer** in Settings, on Windows and Android.
- **Android:** Paste buttons next to secret fields.
- Secure notes no longer show their first line in the list, and their text isn't searchable.
- Added a privacy policy, terms of use, security policy and a troubleshooting guide.
- MyVault is now licensed under GPL-3.0.

## 0.5.1 (3 October 2026)

- Security fixes from an audit. The biggest: the phone now checks that updates are signed by MyVault before offering them, and that the APK is from the same developer.
- The browser connector replies only to the exact MyVault extension.

## 0.5.0 (3 October 2026)

- New interface, sync by QR code, storage for API keys, SSH keys and other secrets, encrypted paper backup, Windows installer, signed updates.

## 0.1 to 0.4 (July 2026)

- First versions: the encrypted vault, the Android app, browser fill and capture, and WiFi sync.
