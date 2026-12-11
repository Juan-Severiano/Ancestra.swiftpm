# App Store preparation

## App

- Name: Ancestra
- Bundle identifier: `com.juansev.Ancestra`
- Version/build: 1.0 / 1
- Platforms: iPhone and iPad, iOS/iPadOS 17+
- Category currently configured: Education
- Marketing URL: https://juansev.dev/ancestra
- Support URL: https://juansev.dev/ancestra/support
- Privacy policy URL: https://juansev.dev/ancestra/privacy
- Support contact: juan.developer@icloud.com

The app has no account, in-app purchases, advertisements, analytics or app-provided server. Family information stays on the device. Apple device backups may include it. The App Store privacy questionnaire should be completed against the final binary and Apple’s current definitions; local-only storage is not developer collection. Email sent voluntarily to support is handled outside the app and described in the public policy.

## Portuguese metadata draft

Subtitle: Sua família, suas histórias

Keywords: família,árvore,genealogia,memórias,história,ancestrais

Description:

Toda família tem uma história. O Ancestra ajuda você a guardar os nomes, as memórias e os laços que conectam gerações.

Comece com uma pessoa e amplie sua árvore com pais, irmãos e filhos. Acrescente uma foto, registre uma lembrança e descubra como cada história se conecta à sua.

- Explore uma árvore visual com navegação e zoom.
- Encontre familiares pela busca por nome e volte ao retrato no canvas.
- Guarde fotos, histórias e datas, mesmo quando nem todos os detalhes forem conhecidos.
- Edite informações e remova cadastros com confirmação.
- Use o aplicativo em português ou inglês, com aparência clara ou escura.

As informações da família ficam no seu dispositivo. Sem conta, anúncios ou rastreamento. Não há sincronização própria entre dispositivos; os backups do sistema dependem dos seus ajustes da Apple.

## English metadata draft

Subtitle: Your family, remembered

Keywords: family,tree,genealogy,memories,stories,ancestors,heritage

Description:

Every family has a story. Ancestra helps you keep the people, memories and connections that bring generations together.

Start with one person and grow your tree with parents, siblings and children. Add a photo, write a memory and give each name a story.

- Explore a visual tree with pan and zoom controls.
- Search for relatives by name and return to their portrait on the canvas.
- Keep photos, stories and optional dates.
- Edit details and confirm before removing a person.
- Use English or Portuguese with light and dark appearances.

Your family information stays on your device. No account, advertising or tracking. Ancestra does not provide its own sync between devices; system backups depend on your Apple settings.

## App Review notes draft

No login or special access is required. Choose Start my tree and save a name; dates and photos are optional. Tap a portrait and choose Parents, Siblings or Children to add a relative. Search finds a person and focuses their portrait on the canvas. Read their story opens the profile, where Edit updates details and Remove person asks for confirmation. About contains privacy and support links. The app is an offline personal family tree and does not publish user content to other people.

## Release gate

- [ ] Review the final interface and icon on physical iPhone and iPad.
- [ ] Check VoiceOver, hardware keyboard navigation and the supported minimum iOS version on appropriate devices.
- [ ] Complete photo selection/save validation on a physical device, including an iCloud image.
- [x] Verify production support/privacy URLs and language switching.
- [x] Confirm App Store Connect app record and bundle identifier availability.
- [ ] Review pricing, distribution countries, age-rating answers, content rights and export-compliance answers with the account owner.
- [x] Create and validate a signed archive with the correct distribution profile.
- [ ] Upload to TestFlight, install and test the uploaded build.
- [ ] Capture final App Store screenshots from the approved build at Apple’s required device sizes.
- [ ] Enter approved metadata and submit for review only after explicit release authorization.

No App Store Connect upload or review submission is performed by running the checks or building the app locally.

## Primary references

- [Submitting to the App Store](https://developer.apple.com/app-store/submitting/)
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Required reason APIs](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- [App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/)

## Distribution preparation

A signed Release archive and an App Store Connect export were generated locally with Xcode 27.2 for version 1.0, build 1. The export options are in `Tools/ExportOptions.appstore.plist`. Upload, processing and store configuration must be verified separately in App Store Connect.

Use `./Tools/archive.sh /absolute/path/Ancestra.xcarchive` for distribution archives. The app playground linker can otherwise record the minimum OS as the SDK version, which App Store Connect rejects. The script passes the installed SDK version at link time, verifies the executable records that SDK and a minimum of iOS 17, and verifies the code signature. It does not upload the archive.
