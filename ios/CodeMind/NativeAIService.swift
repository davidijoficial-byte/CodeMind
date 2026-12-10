import Foundation
import FoundationModels
import Combine

@MainActor
final class NativeAIService: ObservableObject {
    @Published private(set) var status = "Comprobando IA de Apple…"
    @Published private(set) var isAvailable = false

    private var session: LanguageModelSession?

    init() {
        refreshAvailability()
    }

    func refreshAvailability() {
        switch SystemLanguageModel.default.availability {
        case .available:
            isAvailable = true
            status = "IA local de Apple disponible"
        case .unavailable(.deviceNotEligible):
            isAvailable = false
            status = "Este dispositivo no es compatible con Apple Intelligence"
        case .unavailable(.modelNotReady):
            isAvailable = false
            status = "El modelo de Apple todavía no está preparado"
        case .unavailable:
            isAvailable = false
            status = "La IA local de Apple no está disponible"
        }
    }

    func respond(prompt: String, code: String, selectedCode: String?) async throws -> String {
        guard isAvailable else {
            refreshAvailability()
            throw NSError(
                domain: "CodeMind.NativeAI",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: status]
            )
        }

        if session == nil {
            session = LanguageModelSession(instructions: """
            Eres el asistente de programación de CodeMind. Responde siempre en español claro.
            Ayudas a programar en Python. Si el usuario pide modificar, corregir, ampliar o crear código,
            prepara una propuesta completa y segura. Explica brevemente la solución y después escribe
            exactamente [[CODEMIND_PROPOSAL_START]] y [[CODEMIND_PROPOSAL_END]] en líneas separadas.
            Entre esos marcadores incluye un bloque Markdown de Python con el código completo actualizado.
            No afirmes que has modificado el editor: el usuario debe revisar y aplicar la propuesta.
            Si solo pide una explicación, responde sin marcadores ni bloque de propuesta.
            No inventes ejecuciones ni resultados. Si falta contexto esencial, pregunta antes de proponer.
            """)
        }

        let scope = selectedCode == nil
            ? "El cambio se aplica al archivo completo."
            : "El cambio se aplica únicamente al fragmento seleccionado."
        let context = selectedCode ?? code
        let request = """
        Petición del usuario:
        \(prompt)

        Ámbito: \(scope)

        Código de contexto:
        \(String(context.suffix(9000)))
        """
        let response = try await session!.respond(to: request)
        return response.content
    }
}
