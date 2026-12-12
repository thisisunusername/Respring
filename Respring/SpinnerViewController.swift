import UIKit
import WebKit

/// 全屏 WebKit 容器：把 Respring/Web 目录里的 HTML 铺满整个屏幕。
/// 页面内容（转圈动画）由 HTML 自己负责，这里只提供一块干净的、
/// 无边距、无滚动、无缩放、无状态栏的画布。
final class SpinnerViewController: UIViewController {

    // MARK: - 可调开关

    /// 回到前台时是否重新加载页面（转圈动画从头开始播）
    private let reloadOnForeground = true

    /// 是否禁止双指缩放 / 双击缩放（防止用户把动画放大弄歪）
    private let disableZoomGestures = true

    // MARK: - 属性

    private var webView: WKWebView!
    private var entryURL: URL?
    private let placeholderLabel = UILabel()

    // MARK: - 系统 UI 隐藏

    override var prefersStatusBarHidden: Bool { true }
    override var preferredStatusBarUpdateAnimation: UIStatusBarAnimation { .fade }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureWebView()
        configurePlaceholder()
        loadEntryPage()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - WebView 配置

    private func configureWebView() {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.allowsAirPlayForMediaPlayback = false
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.suppressesIncrementalRendering = false
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        if disableZoomGestures {
            let script = """
            document.addEventListener('gesturestart', function (e) { e.preventDefault(); }, { passive: false });
            document.addEventListener('gesturechange', function (e) { e.preventDefault(); }, { passive: false });
            """
            configuration.userContentController.addUserScript(
                WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
            )
        }

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.allowsBackForwardNavigationGestures = false
        webView.allowsLinkPreview = false

        webView.scrollView.backgroundColor = .black
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.scrollView.alwaysBounceVertical = false
        webView.scrollView.alwaysBounceHorizontal = false
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never

        if #available(iOS 15.0, *) {
            webView.underPageBackgroundColor = .black
        }

        #if DEBUG
        if #available(iOS 16.4, *) {
            webView.isInspectable = true // Safari 里可直接审查你的 HTML
        }
        #endif

        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        self.webView = webView
    }

    private func configurePlaceholder() {
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.numberOfLines = 0
        placeholderLabel.textAlignment = .center
        placeholderLabel.textColor = UIColor.white.withAlphaComponent(0.5)
        placeholderLabel.font = .systemFont(ofSize: 15, weight: .regular)
        placeholderLabel.text = "没有找到 index.html\n把它放进 Respring/Web/ 里再重新编译"
        placeholderLabel.isHidden = true

        view.addSubview(placeholderLabel)
        NSLayoutConstraint.activate([
            placeholderLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            placeholderLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            placeholderLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
        ])
    }

    // MARK: - 加载

    private func loadEntryPage() {
        guard let url = Self.entryFileURL() else {
            placeholderLabel.isHidden = false
            #if DEBUG
            print("[Respring] 未在 Bundle 中找到 index.html")
            #endif
            return
        }

        entryURL = url
        placeholderLabel.isHidden = true
        webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
    }

    /// 优先找 Web/index.html（文件夹引用），再退回到 Bundle 根目录的 index.html
    private static func entryFileURL() -> URL? {
        let bundle = Bundle.main
        if let url = bundle.url(forResource: "index", withExtension: "html", subdirectory: "Web") {
            return url
        }
        if let url = bundle.url(forResource: "index", withExtension: "html") {
            return url
        }
        return nil
    }

    @objc private func applicationDidBecomeActive() {
        guard reloadOnForeground, let url = entryURL else { return }
        webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
    }
}

// MARK: - WKNavigationDelegate

extension SpinnerViewController: WKNavigationDelegate {

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        #if DEBUG
        print("[Respring] 页面加载失败: \(error.localizedDescription)")
        #endif
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        #if DEBUG
        print("[Respring] 页面加载失败: \(error.localizedDescription)")
        #endif
    }
}