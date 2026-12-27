import UIKit

/// Размеры текста пузыря, по которым выбирается место времени.
///
/// Каждый замер разбирает markdown и раскладывает текст заново, а тело ячейки
/// пересчитывается при каждом обновлении списка. Результат зависит только от
/// текста, шрифта, ширины и markdown, поэтому считается один раз.
struct TextMetrics: Equatable {
    let width: CGFloat
    let lastLineWidth: CGFloat
    let numberOfLines: Int

    init(text: String, maxWidth: CGFloat, font: UIFont, messageUseMarkdown: Bool) {
        width = text.width(withConstrainedWidth: maxWidth, font: font, messageUseMarkdown: messageUseMarkdown)
        lastLineWidth = text.lastLineWidth(labelWidth: maxWidth, font: font, messageUseMarkdown: messageUseMarkdown)
        numberOfLines = text.numberOfLines(labelWidth: maxWidth, font: font, messageUseMarkdown: messageUseMarkdown)
    }
}

@MainActor
enum TextMetricsCache {
    private final class Key: NSObject {
        let text: String
        let maxWidth: CGFloat
        let font: UIFont
        let messageUseMarkdown: Bool

        init(text: String, maxWidth: CGFloat, font: UIFont, messageUseMarkdown: Bool) {
            self.text = text
            self.maxWidth = maxWidth
            self.font = font
            self.messageUseMarkdown = messageUseMarkdown
        }

        override var hash: Int {
            var hasher = Hasher()
            hasher.combine(text)
            hasher.combine(maxWidth)
            hasher.combine(messageUseMarkdown)
            return hasher.finalize()
        }

        override func isEqual(_ object: Any?) -> Bool {
            guard let other = object as? Key else { return false }
            return maxWidth == other.maxWidth
                && messageUseMarkdown == other.messageUseMarkdown
                && font == other.font
                && text == other.text
        }
    }

    private final class Box {
        let metrics: TextMetrics
        init(_ metrics: TextMetrics) { self.metrics = metrics }
    }

    private static let cache: NSCache<Key, Box> = {
        let cache = NSCache<Key, Box>()
        cache.countLimit = 1000
        return cache
    }()

    static func metrics(for text: String, maxWidth: CGFloat, font: UIFont, messageUseMarkdown: Bool) -> TextMetrics {
        let key = Key(text: text, maxWidth: maxWidth, font: font, messageUseMarkdown: messageUseMarkdown)
        if let box = cache.object(forKey: key) { return box.metrics }
        let metrics = TextMetrics(text: text, maxWidth: maxWidth, font: font, messageUseMarkdown: messageUseMarkdown)
        cache.setObject(Box(metrics), forKey: key)
        return metrics
    }
}
