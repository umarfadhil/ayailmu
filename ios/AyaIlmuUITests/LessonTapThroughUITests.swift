import XCTest

/// Taps through the account-free app as a learner would: start with an Indonesian lesson profile, answer every
/// step of the reviewed maths lesson correctly, finish, relaunch and check the answers are still counted.
///
/// Set TEST_RUNNER_AYAILMU_STORE_SHOTS=<dir> to also save full-resolution screenshots for the App Store listing
/// (an iPhone 17 Pro Max simulator gives the 6.9-inch 1320 × 2868 size).
final class LessonTapThroughUITests: XCTestCase {
    private var app: XCUIApplication!
    private var shotDir: URL? {
        ProcessInfo.processInfo.environment["AYAILMU_STORE_SHOTS"].flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0, isDirectory: true) }
    }

    private enum Answer {
        case type(String)
        case tap(String)
        case slide(Double)
        case tiles([String])
        case pairs([String])
    }

    /// Keyed by text unique to each step of mat-a-local (Indonesian), in the pack's own wording.
    private let answers: [(String, Answer)] = [
        ("Rp4.900", .type("14700")),
        ("Rp18.900", .slide(85_000.0 / 150_000.0)),
        ("48 × 25", .tap("1.200")),
        ("68 × 5", .tap("Benar")),
        ("11 × 52", .type("572")),
        ("Pasangkan setiap soal", .pairs(["120", "400", "385", "396"])),
        ("Rp186.000", .type("46500")),
        ("Rp250.000", .tap("Rp42.000")),
        ("300 km", .slide(75_000.0 / 200_000.0)),
        ("4 × Rp9.950", .tiles(["4 × Rp10.000", "− 4 × Rp50", "= Rp39.800"])),
        ("44 × 25", .tiles(["4"])),
        ("Rp2.950", .type("14750")),
        ("24 × 25", .tap("600")),
    ]

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(id)", "-AppleLocale", "id_ID"]
    }

    func testFullLessonInIndonesianAndProgressSurvivesRelaunch() throws {
        app.launch()
        // First launch: no profile yet. Pick the lesson language and start.
        if app.buttons["Mulai"].waitForExistence(timeout: 10) {
            shot("01-start")
            app.buttons["Bahasa Indonesia"].firstMatch.tap()
            app.buttons["Mulai"].tap()
        }
        let lesson = app.buttons.containing(NSPredicate(format: "label CONTAINS[c] %@", "Hitung")).firstMatch
        XCTAssertTrue(lesson.waitForExistence(timeout: 10), "the reviewed maths lesson is listed")
        shot("02-home")
        lesson.tap()

        var answered = 0
        var shotsTaken: Set<String> = []
        for _ in 0..<40 {
            if app.staticTexts["Sesi hari ini selesai"].waitForExistence(timeout: 1) { break }
            let cont = app.buttons["lesson.continue"]
            if cont.exists && cont.isHittable {
                if answered == 1, shotsTaken.insert("feedback").inserted { shot("05-feedback") }
                cont.tap(); continue
            }
            let seen = app.buttons["Lanjut"].firstMatch
            guard let (key, answer) = answers.first(where: { visible($0.0) }) else {
                if seen.exists { seen.tap(); continue } // info card
                XCTFail("unknown step"); return
            }
            switch answer {
            case .type(let value):
                let field = app.textFields.firstMatch
                field.tap(); field.typeText(value)
                if key == "Rp4.900", shotsTaken.insert("number").inserted { shot("03-number") }
                tapCheck()
            case .tap(let label):
                app.buttons[label].firstMatch.tap()
            case .slide(let position):
                app.sliders.firstMatch.adjust(toNormalizedSliderPosition: position)
                if shotsTaken.insert("slider").inserted { shot("04-slider") }
                tapCheck()
            case .tiles(let labels):
                for label in labels { app.buttons[label].firstMatch.tap() }
                if labels.count > 1, shotsTaken.insert("tiles").inserted { shot("07-tiles") }
                tapCheck()
            case .pairs(let rights):
                for (index, right) in rights.enumerated() {
                    app.buttons["lesson.pair.\(index)"].firstMatch.tap()
                    let choice = app.buttons.matching(NSPredicate(format: "label == %@", right)).firstMatch
                    XCTAssertTrue(choice.waitForExistence(timeout: 3), "menu offers \(right)")
                    choice.tap()
                }
                if shotsTaken.insert("pairs").inserted { shot("06-pairs") }
                tapCheck()
            }
            answered += 1
        }
        XCTAssertTrue(app.staticTexts["Sesi hari ini selesai"].waitForExistence(timeout: 5), "the lesson finishes")
        shot("08-done")
        app.buttons["Kembali ke pelajaran"].tap()

        XCTAssertTrue(progressRow.waitForExistence(timeout: 5), "progress is shown")
        let before = progressValue()
        XCTAssertGreaterThan(before, 0)
        shot("09-progress")

        app.terminate()
        app.launch()
        XCTAssertTrue(progressRow.waitForExistence(timeout: 10), "progress shows after relaunch")
        XCTAssertEqual(progressValue(), before, "answers are kept after a relaunch")
    }

    private func visible(_ text: String) -> Bool {
        app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.exists
    }

    private func tapCheck() {
        let check = app.buttons["lesson.check"]
        if !check.isHittable { app.swipeUp() }
        check.tap()
    }

    /// The «Jawaban sejauh ini» row. LabeledContent may expose label and value as one element or as two.
    private var progressRow: XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", "Jawaban sejauh ini")).firstMatch
    }

    /// The number in the «Jawaban sejauh ini» row.
    private func progressValue() -> Int {
        let row = progressRow
        let own = (row.label + " " + ((row.value as? String) ?? "")).split(whereSeparator: { !$0.isNumber }).last.flatMap { Int($0) }
        if let own { return own }
        let texts = app.staticTexts.allElementsBoundByIndex.map(\.label)
        guard let i = texts.firstIndex(where: { $0.hasPrefix("Jawaban sejauh ini") }), i + 1 < texts.count else { return -1 }
        return Int(texts[i + 1]) ?? -1
    }

    private func shot(_ name: String) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        let attachment = XCTAttachment(data: png, uniformTypeIdentifier: "public.png")
        attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
        guard let dir = shotDir else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? png.write(to: dir.appendingPathComponent("\(name).png"))
    }
}
