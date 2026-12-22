import SwiftUI
import UIKit
import GoogleMobileAds

struct BannerAdView: UIViewRepresentable {
    static let adUnitID = "ca-app-pub-2333443235812507/2525021014"

    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = Self.adUnitID
        banner.rootViewController = Self.topRootViewController()
        banner.load(GADRequest())
        return banner
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {
        if uiView.rootViewController == nil {
            uiView.rootViewController = Self.topRootViewController()
        }
    }

    private static func topRootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
            .rootViewController
    }
}

struct BannerAdContainer: View {
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            BannerAdView()
                .frame(width: 320, height: 50)
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemBackground))
        }
    }
}
