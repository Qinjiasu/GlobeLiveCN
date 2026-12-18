import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var player: RadioPlayer
    @EnvironmentObject private var favorites: FavoritesStore
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var appearance: AppearanceStore
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.openURL) private var openURL

    @State private var selection: Station
    @State private var hintVisible = true
    @State private var toast: ToastMessage?
    @State private var showExplore = false
    @State private var showSettings = false
    @State private var showPro = false
    @State private var paywallReason: ProReason = .general
    @State private var showShare = false
    @State private var showSleepPicker = false
    @State private var clockTick = Date()

    private let clockTimer = Timer.publish(every: 10, on: .main, in: .common).autoconnect()

    init() {
        let lastID = UserDefaults.standard.string(forKey: "globelivecn.last") ?? ""
        let station = StationCatalog.station(lastID)
            ?? StationCatalog.station("zgzs")
            ?? StationCatalog.stations[0]
        _selection = State(initialValue: station)
    }

    private var isNight: Bool { colorScheme == .dark }

    private var favOn: Bool { favorites.isFavorite(selection.id) }

    /// 当前高亮的城市：央广总台 / 曲艺 / 网络台没有城市点，高亮北京。
    private var selectedCityKey: String {
        selection.isOnMap ? selection.city : "北京"
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                background

                ChinaMapCanvas(selectedCityKey: selectedCityKey,
                               isNight: isNight,
                               isChinese: appearance.isChinese,
                               isPulsing: player.isPlayingNow(selection),
                               topInset: proxy.safeAreaInsets.top + 80,
                               bottomInset: proxy.safeAreaInsets.bottom + 250,
                               onSelect: { station in
                                   select(station, playNow: true)
                               })
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    header
                    if hintVisible {
                        hintButton
                    }
                    Spacer(minLength: 0)
                    explorePill
                    nowCard
                }

                if let toast {
                    VStack {
                        ToastView(text: toast.text)
                            .padding(.top, 54)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        Spacer(minLength: 0)
                    }
                    .allowsHitTesting(false)
                }
            }
        }
        .background(Theme.bg0.ignoresSafeArea())
        .onReceive(clockTimer) { _ in clockTick = Date() }
        .onAppear {
            UserDefaults.standard.set(selection.id, forKey: "globelivecn.last")
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                withAnimation(.easeOut(duration: 0.6)) { hintVisible = false }
            }
        }
        .onChange(of: player.failureTick) { _, _ in
            showToast(L10n.t("Can't reach this station — try again"))
        }
        .onChange(of: player.sleepEndedTick) { _, _ in
            showToast(L10n.t("Sleep timer ended — playback stopped"))
        }
        .onChange(of: store.isPro) { _, newValue in
            if newValue {
                Haptics.success()
                showToast(L10n.t("Pro unlocked"))
            }
        }
        .sheet(isPresented: $showExplore) {
            ExploreSheet(selection: selection,
                         onPickStation: { station in
                             showExplore = false
                             select(station, playNow: true)
                         })
                .appAppearance()
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheet(onPickStation: { station in
                showSettings = false
                select(station, playNow: true)
            })
            .appAppearance()
        }
        .sheet(isPresented: $showPro) {
            ProPaywallView(reason: paywallReason)
                .appAppearance()
        }
        .sheet(isPresented: $showShare) {
            PostcardSheet(station: selection, onUpgrade: {
                showShare = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    paywallReason = .postcard
                    showPro = true
                }
            })
            .appAppearance()
        }
        .confirmationDialog(L10n.t("Sleep timer"), isPresented: $showSleepPicker, titleVisibility: .visible) {
            Button(L10n.t("15 min")) { chooseSleep(15) }
            Button(L10n.t("30 min")) { chooseSleep(30) }
            Button(L10n.t("60 min")) { chooseSleep(60) }
            Button(L10n.t("Off"), role: .destructive) { chooseSleep(nil) }
            Button(L10n.t("Cancel"), role: .cancel) {}
        } message: {
            Text(L10n.t("Playback stops on its own when the timer runs out."))
        }
    }

    // MARK: - Background

    private var background: some View {
        RadialGradient(colors: [Theme.bg1, Theme.bg0],
                       center: UnitPoint(x: 0.5, y: 0.08),
                       startRadius: 4,
                       endRadius: 560)
            .ignoresSafeArea()
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    brandTitle
                    tagline
                }
                brandTitle
            }
            Spacer(minLength: 4)
            xPill
            LanguageToggleButton(size: 36)
            ThemeToggleButton(size: 36)
            Button {
                Haptics.tap()
                showSettings = true
            } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Theme.dim)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Theme.card.opacity(0.55)))
                    .overlay(Circle().stroke(Theme.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.t("Settings"))
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
    }

    private var brandTitle: some View {
        Text("GlobeLiveCN")
            .font(.system(size: 18, weight: .bold))
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
    }

    private var tagline: some View {
        Text(L10n.t("China on air · tap to listen"))
            .font(.system(size: 11))
            .foregroundStyle(Theme.faint)
            .lineLimit(1)
    }

    private var xPill: some View {
        Button {
            if let url = AppLinks.xURL { openURL(url) }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "at")
                    .font(.system(size: 12, weight: .bold))
                Text("@Qgg1688")
                    .font(.system(size: 12.5, weight: .medium))
            }
            .foregroundStyle(Theme.dim)
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(Capsule().fill(Theme.card.opacity(0.55)))
            .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.t("Follow @Qgg1688 on X"))
    }

    private var hintButton: some View {
        Button {
            hideHint()
            showExplore = true
        } label: {
            Text(L10n.t("Tap a city to listen"))
                .font(.system(size: 13))
                .tracking(0.3)
                .foregroundStyle(Theme.faint)
                .padding(.vertical, 4)
                .padding(.horizontal, 10)
        }
        .buttonStyle(.plain)
        .padding(.top, 2)
    }

    // MARK: - Explore pill

    private var explorePill: some View {
        Button {
            Haptics.tap()
            showExplore = true
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14, weight: .medium))
                Text(L10n.t("Explore stations"))
                    .font(.system(size: 14, weight: .medium))
            }
            .foregroundStyle(Theme.dim)
            .padding(.horizontal, 16)
            .frame(height: 40)
            .background(Capsule().fill(Theme.card))
            .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 8)
    }

    // MARK: - Now card

    private var nowCard: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(selection.nameLocal)
                            .font(.system(size: 25, weight: .bold))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text(selection.cityName)
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.faint)
                            .lineLimit(1)
                    }
                    HStack(spacing: 8) {
                        Text(selection.genreName)
                            .font(.system(size: 14.5))
                            .foregroundStyle(Theme.ink.opacity(0.9))
                            .lineLimit(1)
                        Text("\(Clock.localTime(date: clockTick)) \(L10n.t("Beijing time"))")
                            .font(Theme.mono(13.5))
                            .foregroundStyle(Theme.dim)
                            .lineLimit(1)
                    }
                    .padding(.top, 6)

                    tagsRow
                        .padding(.top, 8)
                }
                Spacer(minLength: 0)
                playButton
            }
            .padding(.top, 14)
            .padding(.horizontal, 15)

            controlsRow
        }
        .background(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .fill(Theme.card)
                .shadow(color: .black.opacity(isNight ? 0.50 : 0.16), radius: 22, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }

    private func categoryTitle(_ key: String) -> String {
        switch key {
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

    private var tagsRow: some View {
        HStack(spacing: 6) {
            ForEach(selection.tagKeys, id: \.self) { key in
                TagChip(text: categoryTitle(key))
            }
            TagChip(text: "\(selection.kbps) kbps")
            if player.isPlayingNow(selection) {
                LiveTag()
            }
            if let remaining = player.sleepRemaining {
                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .font(.system(size: 10, weight: .semibold))
                    Text(remaining)
                        .font(Theme.mono(12, weight: .semibold))
                }
                .foregroundStyle(Theme.accent)
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .overlay(Capsule().stroke(Theme.accentLine, lineWidth: 1))
            }
        }
        .lineLimit(1)
    }

    private var playButton: some View {
        let active = player.isPlayingNow(selection)
        return Button {
            Haptics.tap()
            player.toggle(selection)
        } label: {
            ZStack {
                Circle()
                    .fill(player.isBusy ? AnyShapeStyle(Theme.card2) : AnyShapeStyle(Theme.accentGradient))
                if player.isBusy {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(Theme.accent)
                } else {
                    Image(systemName: active ? "pause.fill" : "play.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.accentOn)
                        .offset(x: active ? 0 : 1.5)
                }
            }
            .frame(width: 60, height: 60)
            .overlay(Circle().stroke(player.isBusy ? Theme.line : Color.clear, lineWidth: 1))
            .shadow(color: player.isBusy ? .clear : Theme.glow, radius: 12, y: 6)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(active ? L10n.t("Pause") : L10n.t("Play"))
    }

    private var controlsRow: some View {
        HStack(spacing: 6) {
            controlButton("die.face.5", label: L10n.t("Surprise me")) {
                randomStation()
            }
            controlButton(favOn ? "heart.fill" : "heart",
                          label: L10n.t("Favorite"),
                          active: favOn) {
                toggleFavorite()
            }
            controlButton("timer",
                          label: L10n.t("Sleep timer"),
                          active: player.sleepEnd != nil) {
                tapSleep()
            }
            controlButton("list.bullet", label: L10n.t("Explore stations")) {
                Haptics.tap()
                showExplore = true
            }
            controlButton("square.and.arrow.up", label: L10n.t("Share card")) {
                Haptics.tap()
                showShare = true
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Theme.line)
                .frame(height: 1)
                .padding(.horizontal, 15)
        }
    }

    private func controlButton(_ symbol: String, label: String, active: Bool = false,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(active ? Theme.accent : Theme.dim)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(active ? Theme.tint : Color.clear))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: - Actions

    private func select(_ station: Station, playNow: Bool) {
        selection = station
        UserDefaults.standard.set(station.id, forKey: "globelivecn.last")
        if playNow { player.play(station) }
        hideHint()
    }

    private func randomStation() {
        let all = StationCatalog.stations
        guard !all.isEmpty else { return }
        var pick = all[Int.random(in: 0..<all.count)]
        var tries = 0
        while pick.id == selection.id && tries < 10 {
            pick = all[Int.random(in: 0..<all.count)]
            tries += 1
        }
        select(pick, playNow: true)
        showToast("\(pick.nameLocal) · \(pick.genreName)")
        Haptics.tap()
    }

    private func toggleFavorite() {
        switch favorites.toggle(selection.id, isPro: store.isPro) {
        case .added:
            Haptics.tap()
            showToast(L10n.t("Saved"))
        case .removed:
            Haptics.tap()
            showToast(L10n.t("Removed"))
        case .limitReached:
            Haptics.warning()
            paywallReason = .favorites
            showPro = true
        }
    }

    private func tapSleep() {
        Haptics.tap()
        if !store.isPro {
            paywallReason = .sleep
            showPro = true
        } else {
            showSleepPicker = true
        }
    }

    private func chooseSleep(_ minutes: Int?) {
        player.setSleep(minutes: minutes)
        if let minutes {
            showToast(L10n.f("Sleeping in %ld min", minutes))
        } else {
            showToast(L10n.t("Sleep timer off"))
        }
        Haptics.tap()
    }

    private func hideHint() {
        guard hintVisible else { return }
        withAnimation(.easeOut(duration: 0.4)) { hintVisible = false }
    }

    private func showToast(_ text: String) {
        let message = ToastMessage(text: text)
        withAnimation(.easeOut(duration: 0.2)) { toast = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
            if toast?.id == message.id {
                withAnimation(.easeIn(duration: 0.25)) { toast = nil }
            }
        }
    }
}
