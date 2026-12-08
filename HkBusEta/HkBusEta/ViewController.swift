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
        webView.frame = view.bounds
    }

    // 页面加载后强制视口为设备宽度（否则 WKWebView 会按桌面宽度排版，内容缩成一条）
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        let js = """
        (function(){
          var m = document.querySelector('meta[name="viewport"]');
          if (!m) { m = document.createElement('meta'); m.name = 'viewport'; document.head.appendChild(m); }
          m.setAttribute('content', 'width=device-width, initial-scale=1.0, viewport-fit=cover');
          document.documentElement.style.width = '100%';
          document.body.style.width = '100%';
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
