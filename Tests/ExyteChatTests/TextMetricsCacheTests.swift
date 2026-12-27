import XCTest
@testable import ExyteChat

@MainActor
final class TextMetricsCacheTests: XCTestCase {
    func testCachedMetricsMatchDirectMeasurement() {
        let texts = ["Hi", "**bold** and _it_", "a\nb\n", String(repeating: "long text ", count: 40), "🙃🙃", "[link](https://a.b)"]
        for text in texts {
            for size in [15.0, 17.0] {
                for width in [180.0, 260.0] {
                    for markdown in [true, false] {
                        let font = UIFont.systemFont(ofSize: size)
                        // Второй вызов отвечает из кэша.
                        for _ in 0..<2 {
                            let metrics = TextMetricsCache.metrics(for: text, maxWidth: width, font: font, messageUseMarkdown: markdown)
                            XCTAssertEqual(metrics.width, text.width(withConstrainedWidth: width, font: font, messageUseMarkdown: markdown))
                            XCTAssertEqual(metrics.lastLineWidth, text.lastLineWidth(labelWidth: width, font: font, messageUseMarkdown: markdown))
                            XCTAssertEqual(metrics.numberOfLines, text.numberOfLines(labelWidth: width, font: font, messageUseMarkdown: markdown))
                        }
                    }
                }
            }
        }
    }
}
