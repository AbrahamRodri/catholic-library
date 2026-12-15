# Catholic Library for iOS

1. Open Xcode 16 or later and create the app project here: `ios/App/CatholicLibrary.xcodeproj`, product name Catholic Library, SwiftUI, iOS 17. It is not checked in yet.
2. Add the local package: File > Add Package Dependencies > Add Local, choose `ios/Packages/LumenDesign`.
3. In the app's `init`, call `FontRegistrar.registerBundledFonts()`.
4. On the root view, apply `.dynamicTypeSize(...DynamicTypeSize.appMaximum)` and `.pageGround()`.
5. Set `UIUserInterfaceStyle` to `Dark` in the target's Info settings. All three themes are dark.

The package depends on [SwiftUIX](https://github.com/SwiftUIX/SwiftUIX) (MIT), which Xcode fetches by itself. `import LumenDesign` brings both. The build and test commands are in `ios/CLAUDE.md`.
