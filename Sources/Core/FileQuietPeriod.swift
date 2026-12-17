import Foundation

enum FileQuietPeriod {
    struct Pending: LocalizedError {
        var errorDescription: String? {
            L10n.t("O arquivo precisa ficar 120 segundos sem alterações para gerar a prévia.",
                   "The file must be unchanged for 120 seconds before generating a preview.")
        }
    }

    @discardableResult
    static func check(_ url: URL, now: Date = Date()) throws -> URLResourceValues {
        // Foundation caches resource values on URLs. Read the dates again on every check.
        let values = try URL(fileURLWithPath: url.path)
            .resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey, .fileSizeKey])
        guard let modified = values.contentModificationDate,
              now.timeIntervalSince(max(values.creationDate ?? modified, modified)) >= 120 else { throw Pending() }
        return values
    }
}
