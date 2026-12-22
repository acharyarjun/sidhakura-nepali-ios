import SwiftUI
import GoogleMobileAds

struct BannerAdContainer: View {
    // LIVE Sidhakura AdMob iOS banner (pub-2333443235812507) for Tuition Class Manager
    static let adUnitID = "ca-app-pub-2333443235812507/1778740540"
    @State private var adLoaded = false

    private var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("--uitesting")
    }

    var body: some View {
        if !isUITesting {
            BannerAdView(adUnitID: Self.adUnitID, isLoaded: $adLoaded)
                .frame(height: adLoaded ? 50 : 0)
                .frame(maxWidth: .infinity)
                .clipped()
                .background(Color(.secondarySystemBackground))
        }
    }
}

struct BannerAdView: UIViewRepresentable {
    let adUnitID: String
    @Binding var isLoaded: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isLoaded: $isLoaded)
    }

    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = adUnitID
        banner.delegate = context.coordinator
        banner.rootViewController = Self.activeRootViewController()
        banner.load(GADRequest())
        return banner
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {
        if uiView.rootViewController == nil {
            uiView.rootViewController = Self.activeRootViewController()
        }
    }

    private static func activeRootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
    }

    final class Coordinator: NSObject, GADBannerViewDelegate {
        @Binding var isLoaded: Bool

        init(isLoaded: Binding<Bool>) {
            _isLoaded = isLoaded
        }

        func bannerViewDidReceiveAd(_ bannerView: GADBannerView) {
            DispatchQueue.main.async { self.isLoaded = true }
        }

        func bannerView(_ bannerView: GADBannerView, didFailToReceiveAdWithError error: Error) {
            DispatchQueue.main.async { self.isLoaded = false }
        }
    }
}
