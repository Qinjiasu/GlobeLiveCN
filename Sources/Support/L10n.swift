import Foundation

/// 单个入口处理所有用户可见文案。
///
/// 英文原文同时就是 `Localizable.strings` 里的键：中文放在 `zh-Hans.lproj`，英文放在 `en.lproj`。
/// 界面语言可以在 App 里一键切换（顶栏「中 / EN」或设置页），保存在 `globelivecn.lang`；
/// 没有手动选过时跟随系统语言。
enum L10n {
    static let languageKey = "globelivecn.lang"

    /// 当前界面语言是否是中文。
    static var isChinese: Bool {
        if let saved = UserDefaults.standard.string(forKey: languageKey) {
            return saved == "zh"
        }
        let preferred = Bundle.main.preferredLocalizations.first
            ?? Locale.preferredLanguages.first
            ?? "zh-Hans"
        return preferred.lowercased().hasPrefix("zh")
    }

    static func t(_ key: String) -> String {
        NSLocalizedString(key, tableName: nil, bundle: .main, value: key, comment: "")
    }

    static func f(_ key: String, _ args: CVarArg...) -> String {
        String(format: t(key), arguments: args)
    }
}
