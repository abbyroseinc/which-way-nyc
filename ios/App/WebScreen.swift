import SwiftUI
import WebKit

/// Shows the app's own site and nothing else. Any other link opens in Safari.
struct WebScreen: UIViewRepresentable {
    static let host = "abbyroseinc.github.io"
    static let home = URL(string: "https://abbyroseinc.github.io/which-way-nyc/")!

    func makeCoordinator() -> Bridge { Bridge() }
    func makeUIView(context: Context) -> WKWebView {
        let c = WKWebViewConfiguration()
        c.limitsNavigationsToAppBoundDomains = true      // also lets the offline copy work
        c.userContentController.add(context.coordinator, name: "trip")
        let v = WKWebView(frame: .zero, configuration: c)
        v.navigationDelegate = context.coordinator
        v.uiDelegate = context.coordinator
        v.isOpaque = false
        v.backgroundColor = .clear
        v.scrollView.contentInsetAdjustmentBehavior = .never
        v.load(URLRequest(url: Self.home))
        return v
    }
    func updateUIView(_ v: WKWebView, context: Context) {}
}

final class Bridge: NSObject, WKScriptMessageHandler, WKNavigationDelegate, WKUIDelegate {
    private func ours(_ u: URL?) -> Bool { u?.scheme == "https" && u?.host == WebScreen.host && u?.path.hasPrefix("/which-way-nyc") == true }

    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        guard m.name == "trip", m.frameInfo.isMainFrame, m.frameInfo.securityOrigin.host == WebScreen.host, let text = m.body as? String else { return }
        let trip = Trip.read(text)
        Task { await TripCenter.shared.update(trip) }
    }
    func webView(_ v: WKWebView, decidePolicyFor a: WKNavigationAction) async -> WKNavigationActionPolicy {
        if ours(a.request.url) { return .allow }
        if let u = a.request.url, u.scheme == "https", a.navigationType == .linkActivated { await UIApplication.shared.open(u) }
        return .cancel
    }
    func webView(_ v: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = a.request.url, u.scheme == "https" { UIApplication.shared.open(u) }
        return nil
    }
    func webView(_ v: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { if v.url == nil { v.load(URLRequest(url: WebScreen.home, cachePolicy: .returnCacheDataElseLoad)) } }
    }
}
