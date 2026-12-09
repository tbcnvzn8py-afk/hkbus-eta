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
        // 非持久化存储 + 禁用 Service Worker，避免缓存旧页面造成显示异常
        config.websiteDataStore = WKWebsiteDataStore.nonPersistent()

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        view.addSubview(webView)
        webView.translatesAutoresizingMaskIntoConstraints = false
        // 标准全屏：四边约束到 view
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

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 再保证一次：view 与 webView 都是全屏（避免加载早期 bounds 异常）
        view.frame = view.window?.bounds ?? UIScreen.main.bounds
        webView.frame = view.bounds
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // 关键：用百分比高度，不用 100vh / innerHeight（它们在 WKWebView 里会被算错，导致上下黑边）
        let js = """
        (function(){
          var m = document.querySelector('meta[name="viewport"]');
          if (!m) { m = document.createElement('meta'); m.name = 'viewport'; document.head.appendChild(m); }
          m.setAttribute('content', 'width=device-width, initial-scale=1.0, viewport-fit=cover');
          document.documentElement.style.height = '100%';
          document.body.style.minHeight = '100%';
          if (navigator.serviceWorker) { navigator.serviceWorker.getRegistrations().then(function(rs){ rs.forEach(function(r){ r.unregister(); }); }); }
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
