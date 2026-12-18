import SwiftUI

/// SwiftUI 与 UIKit 中国地图之间的桥。
struct ChinaMapCanvas: UIViewRepresentable {
    let selectedCityKey: String
    let isNight: Bool
    let isChinese: Bool
    let isPulsing: Bool
    let topInset: CGFloat
    let bottomInset: CGFloat
    let onSelect: (Station) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> ChinaMapView {
        let view = ChinaMapView()
        let coordinator = context.coordinator
        view.onSelectStation = { station in
            coordinator.parent.onSelect(station)
        }
        view.selectedCityKey = selectedCityKey
        view.isNight = isNight
        view.isChinese = isChinese
        view.isPulsing = isPulsing
        view.topInset = topInset
        view.bottomInset = bottomInset
        return view
    }

    func updateUIView(_ view: ChinaMapView, context: Context) {
        context.coordinator.parent = self
        view.selectedCityKey = selectedCityKey
        view.isNight = isNight
        view.isChinese = isChinese
        view.isPulsing = isPulsing
        view.topInset = topInset
        view.bottomInset = bottomInset
    }

    final class Coordinator {
        var parent: ChinaMapCanvas

        init(_ parent: ChinaMapCanvas) {
            self.parent = parent
        }
    }
}
