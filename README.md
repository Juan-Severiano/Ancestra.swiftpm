# Ancestra

Ancestra is an offline family tree app for iPhone and iPad, built with SwiftUI. It keeps names, optional dates, stories, relationships and chosen photos on the device.

## Run

Open `Package.swift` or this `.swiftpm` folder in Xcode. Select the Ancestra scheme and an iPhone or iPad simulator, then Run. Requires iOS 17 or later. The December 2026 preparation was built with Xcode 27.2.

```sh
xcodebuild -scheme Ancestra -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
./Tools/check.sh
```

The checks compile the real model, layout calculator and view model on macOS. UIKit photos and storage are replaced by isolated test doubles, so the checks do not read or write a real family tree. They cover dates, legacy JSON, relationships, edits, removal, failed photo saves and actual font registration. Simulator and physical-device checks complement them.

## Interface

Fraunces provides the expressive serif headings; system text keeps forms and longer stories easy to read. Fonts ship inside the app and do not require a download. The complete SIL Open Font License is in `Resources/Fonts/OFL.txt` and is accessible in About. Palette tokens support light and dark appearances.

The first person needs only a name. Tap a person to read or edit their story and add relatives. The canvas stays full-screen, with organic branches and leaves that grow as relatives are added. Search opens a secondary list and returns to the selected person on the canvas. Unknown dates remain optional. Removal asks for confirmation and keeps other people in the tree.

## Data

The original `ancestraFamilyTree` UserDefaults key and `Documents/FamilyPhotos` directory are preserved. Existing records decode without the optional sibling links added in this version. Photos are selected with the system PhotosPicker; no broad photo-library permission is requested. The privacy manifest declares UserDefaults access within the app.

There is no account, server, advertising, analytics or app-provided cloud synchronization. Apple device backups may include local data, depending on device settings. Deleting the app removes local data.

## Publication

See [APP_STORE.md](APP_STORE.md) for metadata drafts, public URLs and final submission checks. Build and UI validation do not publish an app. Signed distribution, TestFlight and review submission are separate release steps.
