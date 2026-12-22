import SwiftUI
import UIKit
import GoogleMobileAds
import UserMessagingPlatform
import AppTrackingTransparency

/// Google UMP consent (GDPR/EEA) -> ATT prompt -> Mobile Ads SDK start. Ads only load after canRequestAds.
final class ConsentAdsManager: ObservableObject {
    static let shared = ConsentAdsManager()
    @Published var ready = false
    @Published var privacyOptionsRequired = false
    private var started = false

    func start() {
        let params = UMPRequestParameters()
        UMPConsentInformation.sharedInstance.requestConsentInfoUpdate(with: params) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                UMPConsentForm.loadAndPresentIfRequired(from: Self.topViewController()) { _ in
                    self.refreshPrivacyFlag()
                    self.startAdsIfAllowed()
                }
            }
        }
        // Returning users with stored consent need not wait for the network round trip.
        if UMPConsentInformation.sharedInstance.canRequestAds { startAdsIfAllowed() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            guard let self = self, !self.started else { return }
            if UMPConsentInformation.sharedInstance.consentStatus != .required { self.startAdsIfAllowed() }
        }
    }

    private func refreshPrivacyFlag() {
        privacyOptionsRequired = UMPConsentInformation.sharedInstance.privacyOptionsRequirementStatus == .required
    }

    private func startAdsIfAllowed() {
        guard !started, UMPConsentInformation.sharedInstance.canRequestAds else { return }
        started = true
        let launch = {
            GADMobileAds.sharedInstance().start { [weak self] _ in
                DispatchQueue.main.async { self?.ready = true }
            }
        }
        if #available(iOS 14, *) {
            ATTrackingManager.requestTrackingAuthorization { _ in DispatchQueue.main.async { launch() } }
        } else {
            launch()
        }
    }

    func showPrivacyOptions() {
        UMPConsentForm.presentPrivacyOptionsForm(from: Self.topViewController()) { _ in }
    }

    static func topViewController() -> UIViewController? {
        let root = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
            .rootViewController
        var top = root
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}

struct BannerAdContainer: View {
    // LIVE Sidhakura AdMob iOS banner (pub-2333443235812507) for Local Services Near Me
    static let adUnitID = "ca-app-pub-2333443235812507/3024373600"
    @ObservedObject private var consent = ConsentAdsManager.shared
    @State private var adLoaded = false

    private var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("--uitesting")
    }

    var body: some View {
        if !isUITesting && consent.ready {
            BannerAdView(adUnitID: Self.adUnitID, isLoaded: $adLoaded)
                .frame(height: adLoaded ? 50 : 0)
                .frame(maxWidth: .infinity)
                .clipped()
                .background(LSTheme.cardBg)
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
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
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
