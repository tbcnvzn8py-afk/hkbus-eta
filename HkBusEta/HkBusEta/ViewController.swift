import UIKit
import WebKit
import CoreLocation

class ViewController: UIViewController, WKNavigationDelegate, CLLocationManagerDelegate {
    private var webView: WKWebView!
    private let locationManager = CLLocationManager()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true
        // 用默认数据存储，localStorage / Service Worker 才能保留（收藏、设置、离线）
        config.websiteDataStore = WKWebsiteDataStore.default()

        // 直接用全屏 frame + autoresizing，避免 Auto Layout 在部分设备上失效
        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(webView)

        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()

        if let url = Bundle.main.url(forResource: "hk-bus-eta", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        webView.frame = view.bounds   // 始终保持全屏
    }

    // 外部链接用系统浏览器打开（高德/百度/Apple 地图导航等）
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url,
           let scheme = url.scheme, ["http", "https"].contains(scheme), url.host != nil {
            if url.absoluteString.contains("amap.com") || url.absoluteString.contains("baidu.com") || url.absoluteString.contains("maps.apple.com") || url.absoluteString.contains("google.com") {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
                decisionHandler(.cancel)
                return
            }
        }
        decisionHandler(.allow)
    }
}
