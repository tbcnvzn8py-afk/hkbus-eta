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
        config.websiteDataStore = WKWebsiteDataStore.default()

        // 标准全屏：Auto Layout 四边约束到 view（不手动设 frame，避免高度被算错）
        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.overrideUserInterfaceStyle = .unspecified   // 跟随系统深浅色
        view.addSubview(webView)
        webView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])

        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()

        if let url = Bundle.main.url(forResource: "hk-bus-eta", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // 用真实视口高度，避免 100vh 在 WKWebView 里被算错而露出上下黑边
        let js = """
        (function(){
          var m = document.querySelector('meta[name="viewport"]');
          if (!m) { m = document.createElement('meta'); m.name = 'viewport'; document.head.appendChild(m); }
          m.setAttribute('content', 'width=device-width, initial-scale=1.0, viewport-fit=cover');
          var h = window.innerHeight + 'px';
          document.documentElement.style.height = h;
          document.body.style.minHeight = h;
          document.body.style.margin = '0';
        })();
        """
        webView.evaluateJavaScript(js, completionHandler: nil)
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
