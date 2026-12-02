import SwiftUI
import WebKit

/// Endereço do app publicado. O conteúdo (vagas, visual) atualiza sozinho: não precisa gerar um IPA novo a cada mudança.
let appURL = URL(string: "https://caca-vagas-mu.vercel.app/?source=ios")!
private let cream = UIColor(red: 0.961, green: 0.937, blue: 0.886, alpha: 1)

struct WebContainer: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()          // guarda localStorage (descartadas, enviadas) entre aberturas
        cfg.allowsInlineMediaPlayback = true
        let web = WKWebView(frame: .zero, configuration: cfg)
        web.navigationDelegate = context.coordinator
        web.uiDelegate = context.coordinator
        web.scrollView.contentInsetAdjustmentBehavior = .never   // o CSS usa env(safe-area-inset-*)
        web.scrollView.bounces = false
        web.isOpaque = false
        web.backgroundColor = cream
        web.scrollView.backgroundColor = cream
        web.load(URLRequest(url: appURL))
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private func openOutside(_ url: URL) { UIApplication.shared.open(url, options: [:], completionHandler: nil) }

        // Links para outros sites (vaga na Gupy, LinkedIn) abrem fora do app: o LinkedIn abre no app dele.
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else { decisionHandler(.allow); return }
            let isMainFrame = navigationAction.targetFrame?.isMainFrame ?? true
            let internal_ = url.host == appURL.host || url.scheme == "about" || url.scheme == "data" || url.scheme == "blob"
            if isMainFrame && !internal_ && navigationAction.navigationType == .linkActivated {
                openOutside(url); decisionHandler(.cancel); return
            }
            decisionHandler(.allow)
        }

        // window.open(url, '_blank') do app
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url { openOutside(url) }
            return nil
        }

        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(false) })
            a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
            UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController?.present(a, animated: true)
        }

        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
            UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController?.present(a, animated: true)
        }

        func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
            let a = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
            a.addTextField { $0.text = defaultText }
            a.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in completionHandler(nil) })
            a.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(a.textFields?.first?.text) })
            UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController?.present(a, animated: true)
        }

        // Sem internet: mostra uma tela simples com botão para tentar de novo.
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { showOffline(webView) }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { showOffline(webView) }

        private func showOffline(_ webView: WKWebView) {
            let html = """
            <meta name='viewport' content='width=device-width,initial-scale=1'>
            <body style='margin:0;background:#f5efe2;color:#141414;font-family:-apple-system,sans-serif;display:grid;place-items:center;min-height:100vh;text-align:center'>
            <div style='padding:32px'><div style='font-size:28px;font-weight:800;margin-bottom:8px'>Sem conexão</div>
            <p style='color:#6f6a5f'>Não consegui carregar as vagas agora.</p>
            <a href='\(appURL.absoluteString)' style='display:inline-block;margin-top:12px;background:#d4f76a;color:#141414;padding:14px 26px;border-radius:999px;font-weight:700;text-decoration:none'>Tentar de novo</a></div></body>
            """
            webView.loadHTMLString(html, baseURL: appURL)
        }
    }
}
