import GoogleMobileAds
import SwiftUI
import UIKit

enum AdMobConfig {
    static let appID = "ca-app-pub-2333443235812507~2687663381"
    static let bannerUnitID = "ca-app-pub-2333443235812507/6794429355"
}

struct BannerAdView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
            GADBannerViewRepresentable(adUnitID: AdMobConfig.bannerUnitID)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
        }
        .frame(height: 54)
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
    }
}

private struct GADBannerViewRepresentable: UIViewRepresentable {
    let adUnitID: String

    func makeUIView(context: Context) -> GADBannerView {
        let banner = GADBannerView(adSize: GADAdSizeBanner)
        banner.adUnitID = adUnitID
        banner.rootViewController = Self.topViewController()
        banner.load(GADRequest())
        return banner
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {
        if uiView.rootViewController == nil {
            uiView.rootViewController = Self.topViewController()
        }
    }

    private static func topViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?
            .rootViewController
    }
}
