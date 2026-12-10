import SwiftUI
import WebKit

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
    private let appURL = URL(string: "https://davidijoficial-byte.github.io/CodeMind/")!

    func makeCoordinator() -> Coordinator {
        Coordinator(ai: ai)
    }

    func makeUIView(context: Context) -> WKWebView {
        let contentController = WKUserContentController()
        contentController.add(context.coordinator, name: "codeMindAI")

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = contentController
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor.black
        webView.scrollView.backgroundColor = UIColor.black
        webView.navigationDelegate = context.coordinator
        webView.load(URLRequest(url: appURL))
        context.coordinator.webView = webView
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "codeMindAI")
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        private let ai: NativeAIService
        weak var webView: WKWebView?

        init(ai: NativeAIService) {
            self.ai = ai
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            let available = ai.isAvailable ? "true" : "false"
            webView.evaluateJavaScript("window.CodeMindNativeAIAvailable = \(available);")
        }

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            guard message.name == "codeMindAI",
                  let body = message.body as? [String: Any],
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

        @MainActor
        private func sendToWebView(_ payload: [String: Any]) {
            guard let webView,
                  let data = try? JSONSerialization.data(withJSONObject: payload),
                  let json = String(data: data, encoding: .utf8) else { return }
            webView.evaluateJavaScript("window.receiveNativeAIResponse && window.receiveNativeAIResponse(\(json));")
        }
    }
}
