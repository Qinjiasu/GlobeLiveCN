import SwiftUI

/// 探索面板：搜索 + 分类筛选 + 城市筛选 + 全部 127 家电台列表。
struct ExploreSheet: View {
    let selection: Station
    let onPickStation: (Station) -> Void

    @EnvironmentObject private var favorites: FavoritesStore
    @EnvironmentObject private var appearance: AppearanceStore
    @Environment(\.dismiss) private var dismiss

    @State private var category = "all"
    @State private var city = "all"
    @State private var query = ""

    private var filtered: [Station] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return StationCatalog.stations.filter { station in
            if category != "all" && !station.categories.contains(category) { return false }
            if city != "all" && station.city != city { return false }
            if !q.isEmpty {
                let hay = [station.name, station.nameEn, station.city, station.cityEn,
                           station.genreZh, station.genreEn].joined(separator: " ").lowercased()
                if !hay.contains(q) { return false }
            }
            return true
        }
    }

    private func categoryTitle(_ key: String) -> String {
        switch key {
        case "all": return L10n.t("All")
        case "cnr": return L10n.t("CNR")
        case "city": return L10n.t("Cities")
        case "news": return L10n.t("News")
        case "traffic": return L10n.t("Traffic")
        case "music": return L10n.t("Music")
        case "story": return L10n.t("Crosstalk & stories")
        case "opera": return L10n.t("Opera")
        case "nostalgia": return L10n.t("Golden hits")
        case "hmt": return L10n.t("HK · Macau · Taiwan")
        default: return key
        }
    }

    private func cityLabel(_ zh: String) -> String {
        if L10n.isChinese { return zh }
        if let hit = StationCatalog.stations.first(where: { $0.city == zh }), !hit.cityEn.isEmpty {
            return hit.cityEn
        }
        return zh
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title: L10n.t("Explore stations")) { dismiss() }

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    searchBox
                    categoryChips
                    cityChips
                    stationList
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 30)
            }
        }
        .background(Theme.sheet.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Search

    private var searchBox: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.dim)
            TextField(L10n.t("Search stations, cities"), text: $query)
                .font(.system(size: 16))
                .foregroundStyle(Theme.ink)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card3.opacity(0.7)))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.line, lineWidth: 1))
        .padding(.top, 2)
        .padding(.bottom, 10)
    }

    // MARK: - Chips

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(StationCatalog.categoryKeys, id: \.self) { key in
                    chip(title: categoryTitle(key), isOn: category == key) {
                        category = key
                        Haptics.select()
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .padding(.bottom, 8)
    }

    private var cityChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: L10n.t("All cities"), isOn: city == "all") {
                    city = "all"
                    Haptics.select()
                }
                ForEach(StationCatalog.cityNames, id: \.self) { name in
                    chip(title: cityLabel(name), isOn: city == name) {
                        city = name
                        Haptics.select()
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .padding(.bottom, 10)
    }

    private func chip(title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: isOn ? .semibold : .regular))
                .foregroundStyle(isOn ? Theme.bg1 : Theme.dim)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(Capsule().fill(isOn ? Theme.ink : Color.clear))
                .overlay(Capsule().stroke(isOn ? Color.clear : Theme.line, lineWidth: 1))
                .fixedSize(horizontal: true, vertical: false)
        }
        .buttonStyle(.plain)
    }

    // MARK: - List

    private var stationList: some View {
        let list = filtered
        return VStack(alignment: .leading, spacing: 0) {
            PanelTitle(text: L10n.f("%ld stations", list.count))
            if list.isEmpty {
                Text(L10n.t("No station matches — try another keyword."))
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.faint)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
            }
            ForEach(list) { station in
                Button {
                    Haptics.tap()
                    onPickStation(station)
                } label: {
                    HStack(spacing: 11) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(station.nameLocal + (favorites.isFavorite(station.id) ? "  ♥" : ""))
                                .font(.system(size: 16.5))
                                .foregroundStyle(station.id == selection.id ? Theme.accent : Theme.ink)
                                .multilineTextAlignment(.leading)
                            Text("\(station.cityName) · \(station.genreName)")
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.faint)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 6)
                        Text("\(station.kbps)k")
                            .font(.system(size: 12.5))
                            .foregroundStyle(Theme.faint)
                    }
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(Theme.line).frame(height: 1)
                }
            }
        }
    }
}
