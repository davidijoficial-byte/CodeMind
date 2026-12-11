import SwiftUI
import WebKit
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var ai = NativeAIService()

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .foregroundStyle(Color(red: 0.72, green: 0.45, blue: 1.0))
                Text("CodeMind")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Circle()
                    .fill(ai.isAvailable ? Color.green : Color.orange)
                    .frame(width: 7, height: 7)
                Text(ai.status)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(1)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(red: 0.07, green: 0.04, blue: 0.11))

            CodeMindWebView(ai: ai)
                .ignoresSafeArea(edges: .bottom)
        }
        .background(Color.black)
        .preferredColorScheme(.dark)
    }
}

private struct CodeMindWebView: UIViewRepresentable {
    @ObservedObject var ai: NativeAIService
    private let appURL = URL(string: "https://davidijoficial-byte.github.io/CodeMind/?ios_build=20261211-3")!

    func makeCoordinator() -> Coordinator {
        Coordinator(ai: ai)
    }

    func makeUIView(context: Context) -> WKWebView {
        let contentController = WKUserContentController()
        contentController.add(context.coordinator, name: "codeMindAI")
        contentController.add(context.coordinator, name: "codeMindFiles")
        let iosMarker = WKUserScript(source: "window.__CODEMIND_IOS__ = true;", injectionTime: .atDocumentStart, forMainFrameOnly: true)
        contentController.addUserScript(iosMarker)

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = contentController
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor.black
        webView.scrollView.backgroundColor = UIColor.black
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        context.coordinator.webView = webView
        var request = URLRequest(url: appURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
        webView.load(request)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "codeMindAI")
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "codeMindFiles")
        webView.navigationDelegate = nil
        webView.uiDelegate = nil
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler, WKUIDelegate, UIDocumentPickerDelegate {
        private let ai: NativeAIService
        weak var webView: WKWebView?
        private var clearedLegacyWebCache = false

        init(ai: NativeAIService) {
            self.ai = ai
        }

        private func topViewController() -> UIViewController? {
            guard var top = webView?.window?.rootViewController else { return nil }
            while let presented = top.presentedViewController {
                top = presented
            }
            return top
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptAlertPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping () -> Void
        ) {
            DispatchQueue.main.async {
                guard let presenter = self.topViewController() else {
                    completionHandler()
                    return
                }
                let alert = UIAlertController(title: "CodeMind", message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in
                    completionHandler()
                })
                presenter.present(alert, animated: true)
            }
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptConfirmPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (Bool) -> Void
        ) {
            DispatchQueue.main.async {
                guard let presenter = self.topViewController() else {
                    completionHandler(false)
                    return
                }
                let alert = UIAlertController(title: "Confirmar", message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in
                    completionHandler(false)
                })
                alert.addAction(UIAlertAction(title: "Aceptar", style: .default) { _ in
                    completionHandler(true)
                })
                presenter.present(alert, animated: true)
            }
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptTextInputPanelWithPrompt prompt: String,
            defaultText: String?,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (String?) -> Void
        ) {
            DispatchQueue.main.async {
                guard let presenter = self.topViewController() else {
                    completionHandler(nil)
                    return
                }
                let alert = UIAlertController(title: prompt, message: nil, preferredStyle: .alert)
                alert.addTextField { field in
                    field.text = defaultText
                    field.autocorrectionType = .no
                    field.autocapitalizationType = .none
                    field.clearButtonMode = .whileEditing
                }
                alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in
                    completionHandler(nil)
                })
                alert.addAction(UIAlertAction(title: "Crear", style: .default) { _ in
                    completionHandler(alert.textFields?.first?.text ?? "")
                })
                presenter.present(alert, animated: true)
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            if !clearedLegacyWebCache {
                clearedLegacyWebCache = true
                let cleanup = "Promise.all([navigator.serviceWorker ? navigator.serviceWorker.getRegistrations().then(rs => Promise.all(rs.map(r => r.unregister()))) : Promise.resolve(), window.caches ? caches.keys().then(keys => Promise.all(keys.map(k => caches.delete(k)))) : Promise.resolve()])"
                webView.evaluateJavaScript(cleanup) { _, _ in
                    var request = URLRequest(url: self.freshAppURL(), cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
                    request.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
                    webView.load(request)
                }
                return
            }
            let available = ai.isAvailable ? "true" : "false"
            webView.evaluateJavaScript("window.CodeMindNativeAIAvailable = \(available);")
        }

        private func freshAppURL() -> URL {
            var components = URLComponents(string: "https://davidijoficial-byte.github.io/CodeMind/")!
            components.queryItems = [URLQueryItem(name: "ios_refresh", value: "20261211-3")]
            return components.url!
        }

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            guard let body = message.body as? [String: Any] else { return }
            if message.name == "codeMindFiles" {
                handleFileAction(body)
                return
            }
            guard message.name == "codeMindAI",
                  let prompt = body["prompt"] as? String,
                  let code = body["code"] as? String else { return }

            let selectedCode = body["selectedCode"] as? String
            Task { @MainActor in
                do {
                    let reply = try await ai.respond(
                        prompt: prompt,
                        code: code,
                        selectedCode: selectedCode
                    )
                    sendToWebView(["ok": true, "reply": reply])
                } catch {
                    sendToWebView(["ok": false, "error": error.localizedDescription])
                }
            }
        }

        private func handleFileAction(_ body: [String: Any]) {
            guard let action = body["action"] as? String else { return }
            DispatchQueue.main.async {
                guard let presenter = self.topViewController() else { return }
                if action == "import" {
                    let pythonType = UTType(filenameExtension: "py") ?? .plainText
                    let picker = UIDocumentPickerViewController(forOpeningContentTypes: [pythonType, .plainText], asCopy: true)
                    picker.delegate = self
                    presenter.present(picker, animated: true)
                } else if action == "export",
                          let filename = body["filename"] as? String,
                          let content = body["content"] as? String {
                    let safeName = URL(fileURLWithPath: filename).lastPathComponent
                    let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(safeName)
                    do {
                        try Data(content.utf8).write(to: fileURL, options: .atomic)
                        let activity = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
                        if let popover = activity.popoverPresentationController {
                            popover.sourceView = presenter.view
                            popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 0, height: 0)
                            popover.permittedArrowDirections = []
                        }
                        presenter.present(activity, animated: true)
                    } catch {
                        let alert = UIAlertController(title: "No se pudo exportar", message: error.localizedDescription, preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
                        presenter.present(alert, animated: true)
                    }
                }
            }
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            let didAccess = url.startAccessingSecurityScopedResource()
            defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                guard let content = String(data: data, encoding: .utf8) else {
                    throw NSError(domain: "CodeMindFileImport", code: 1, userInfo: [NSLocalizedDescriptionKey: "El archivo no contiene texto UTF-8 válido."])
                }
                let payload: [String: Any] = ["name": url.lastPathComponent, "content": content]
                guard let webView, let jsonData = try? JSONSerialization.data(withJSONObject: payload),
                      let json = String(data: jsonData, encoding: .utf8) else { return }
                webView.evaluateJavaScript("window.CodeMindNativeFileImported && window.CodeMindNativeFileImported(\\(json));")
            } catch {
                let alert = UIAlertController(title: "No se pudo importar", message: error.localizedDescription, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
                topViewController()?.present(alert, animated: true)
            }
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {}

        @MainActor
        private func sendToWebView(_ payload: [String: Any]) {
            guard let webView,
                  let data = try? JSONSerialization.data(withJSONObject: payload),
                  let json = String(data: data, encoding: .utf8) else { return }
            webView.evaluateJavaScript("window.receiveNativeAIResponse && window.receiveNativeAIResponse(\(json));")
        }
    }
}
