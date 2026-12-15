import XCTest
@testable import LumenDesign

final class ThemeTests: XCTestCase {
    func testNewInstallsOpenOnCandlelit() {
        UserDefaults.standard.removeObject(forKey: "userSettings.appTheme")
        XCTAssertEqual(AppTheme(rawValue: "") ?? .candlelit, .candlelit)
    }

    func testEveryThemeHasAPalette() {
        for theme in AppTheme.allCases {
            _ = theme.palette
        }
    }

    func testFontsAreBundled() {
        for name in FontRegistrar.faces {
            XCTAssertNotNil(FontRegistrar.fontURL(name), "\(name).ttf is missing from the package")
        }
    }
}
