import AVFoundation
import Combine
import Foundation
import MediaPlayer

/// 原生 AVPlayer 直连公开电台直播流：没有中转、没有分段续接。
/// 一家电台可以带多个候选流地址（蜻蜓 HLS 优先、MP3 镜像兜底），连不上自动换下一个。
/// 同时管睡眠定时停播与锁屏「正在播放」。
final class RadioPlayer: NSObject, ObservableObject {
    static let shared = RadioPlayer()

    @Published private(set) var isPlaying = false
    @Published private(set) var isBusy = false
    @Published private(set) var playingID: String?
    @Published private(set) var sleepEnd: Date?
    @Published private(set) var sleepRemaining: String?
    @Published private(set) var failureTick = 0
    @Published private(set) var sleepEndedTick = 0

    private let player = AVPlayer()
    private var statusObserver: NSKeyValueObservation?
    private var itemCancellables = Set<AnyCancellable>()
    private var connectTimeout: DispatchWorkItem?
    private var sleepCancellable: AnyCancellable?
    private var lastStation: Station?
    private var candidates: [URL] = []
    private var candidateIndex = 0
    private var nowTitle = ""
    private var nowSubtitle = ""

    override init() {
        super.init()
        player.automaticallyWaitsToMinimizeStalling = true
        player.actionAtItemEnd = .pause
        statusObserver = player.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
            let status = player.timeControlStatus
            DispatchQueue.main.async {
                self?.handleTimeControl(status)
            }
        }
        setupRemoteCommands()
    }

    func isPlayingNow(_ station: Station) -> Bool {
        isPlaying && playingID == station.id
    }

    /// 按一下播放键：正在播这一家就停，否则切到这一家。
    func toggle(_ station: Station) {
        if isPlaying && playingID == station.id {
            pause()
        } else {
            play(station)
        }
    }

    func play(_ station: Station) {
        let urls = station.streamURLs
        guard !urls.isEmpty else {
            handleFailure(force: true)
            return
        }
        configureSession()
        cancelConnectTimeout()
        itemCancellables.removeAll()
        player.pause()
        player.replaceCurrentItem(with: nil)

        candidates = urls
        candidateIndex = 0
        lastStation = station
        playingID = station.id
        nowTitle = station.nameLocal
        nowSubtitle = station.cityName
        isPlaying = true
        isBusy = true

        startCurrentCandidate()
        updateNowPlaying()
    }

    private func startCurrentCandidate() {
        guard candidateIndex < candidates.count else {
            handleFailure(force: true)
            return
        }
        cancelConnectTimeout()
        itemCancellables.removeAll()
        let item = AVPlayerItem(url: candidates[candidateIndex])
        item.preferredForwardBufferDuration = 2
        observeItem(item)
        player.replaceCurrentItem(with: item)
        player.play()
        armConnectTimeout()
    }

    func pause() {
        cancelConnectTimeout()
        itemCancellables.removeAll()
        player.pause()
        player.replaceCurrentItem(with: nil)
        isPlaying = false
        isBusy = false
        playingID = nil
        candidates = []
        candidateIndex = 0
        clearNowPlaying()
    }

    // MARK: - Sleep timer

    /// 传 nil 或 0 就是关掉定时。只有 Pro 才在界面上开放。
    func setSleep(minutes: Int?) {
        sleepCancellable?.cancel()
        sleepCancellable = nil
        guard let minutes, minutes > 0 else {
            sleepEnd = nil
            sleepRemaining = nil
            return
        }
        sleepEnd = Date().addingTimeInterval(Double(minutes) * 60)
        refreshSleepRemaining()
        sleepCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.sleepTick()
            }
    }

    private func sleepTick() {
        guard let end = sleepEnd else { return }
        let left = Int(end.timeIntervalSinceNow.rounded(.up))
        if left <= 0 {
            sleepCancellable?.cancel()
            sleepCancellable = nil
            sleepEnd = nil
            sleepRemaining = nil
            pause()
            sleepEndedTick += 1
        } else {
            sleepRemaining = Clock.countdown(left)
        }
    }

    private func refreshSleepRemaining() {
        guard let end = sleepEnd else {
            sleepRemaining = nil
            return
        }
        let left = max(0, Int(end.timeIntervalSinceNow.rounded(.up)))
        sleepRemaining = Clock.countdown(left)
    }

    var sleepMinutesRemaining: Int? {
        guard let end = sleepEnd else { return nil }
        let left = Int(end.timeIntervalSinceNow.rounded(.up))
        return max(0, Int(ceil(Double(left) / 60.0)))
    }

    // MARK: - Internals

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
    }

    private func observeItem(_ item: AVPlayerItem) {
        item.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                if status == .failed {
                    self?.advanceCandidateOrFail()
                }
            }
            .store(in: &itemCancellables)

        NotificationCenter.default.publisher(for: .AVPlayerItemFailedToPlayToEndTime, object: item)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.advanceCandidateOrFail()
            }
            .store(in: &itemCancellables)
    }

    private func handleTimeControl(_ status: AVPlayer.TimeControlStatus) {
        switch status {
        case .playing:
            cancelConnectTimeout()
            isBusy = false
        case .waitingToPlayAtSpecifiedRate:
            if isPlaying {
                isBusy = true
            }
        case .paused:
            if !isPlaying {
                isBusy = false
            }
        @unknown default:
            break
        }
    }

    private func armConnectTimeout() {
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isPlaying, self.isBusy else { return }
            if self.player.timeControlStatus != .playing {
                self.advanceCandidateOrFail()
            }
        }
        connectTimeout = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 12, execute: work)
    }

    private func cancelConnectTimeout() {
        connectTimeout?.cancel()
        connectTimeout = nil
    }

    /// 当前候选流失败：还有备用地址就继续试，否则整家电台算失败。
    private func advanceCandidateOrFail() {
        guard isPlaying else { return }
        cancelConnectTimeout()
        itemCancellables.removeAll()
        player.pause()
        player.replaceCurrentItem(with: nil)
        if candidateIndex + 1 < candidates.count {
            candidateIndex += 1
            isBusy = true
            startCurrentCandidate()
            return
        }
        handleFailure()
    }

    private func handleFailure(force: Bool = false) {
        guard isPlaying || force else { return }
        cancelConnectTimeout()
        itemCancellables.removeAll()
        player.pause()
        player.replaceCurrentItem(with: nil)
        isPlaying = false
        isBusy = false
        playingID = nil
        candidates = []
        candidateIndex = 0
        failureTick += 1
        clearNowPlaying()
    }

    // MARK: - Now Playing / remote commands

    private func updateNowPlaying() {
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: nowTitle,
            MPMediaItemPropertyArtist: nowSubtitle,
            MPNowPlayingInfoPropertyIsLiveStream: true
        ]
        info[MPNowPlayingInfoPropertyPlaybackRate] = 1.0
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func clearNowPlaying() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        _ = center.playCommand.addTarget { [weak self] _ in
            guard let self, let station = self.lastStation else { return .commandFailed }
            if !self.isPlaying {
                self.play(station)
            }
            return .success
        }
        _ = center.pauseCommand.addTarget { [weak self] _ in
            guard let self else { return .commandFailed }
            self.pause()
            return .success
        }
        _ = center.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard let self, let station = self.lastStation else { return .commandFailed }
            self.toggle(station)
            return .success
        }
    }
}
