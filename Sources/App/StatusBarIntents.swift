
import AppIntents
import Foundation

private enum StatusPresetIntentError: LocalizedError {
    case emptyName
    case presetNotFound(String)

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Enter a preset name."
        case .presetNotFound(let name):
            return "Could not find the saved preset: \(name)"
        }
    }
}

struct ApplyStatusPresetIntent: AppIntent {
    static var title: LocalizedStringResource = "Apply Status Bar Preset"

    static var description = IntentDescription(
        "Apply a saved Samae status bar preset."
    )

    static var openAppWhenRun = true

    @Parameter(title: "Preset Name")
    var presetName: String

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let name = presetName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !name.isEmpty else {
            throw StatusPresetIntentError.emptyName
        }

        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]

        let presetsURL = documents
            .appendingPathComponent("Samae")
            .appendingPathComponent("status-presets.json")

        let data = try Data(contentsOf: presetsURL)

        let presets = try JSONDecoder().decode(
            [StatusPreset].self,
            from: data
        )

        guard let preset = presets.first(where: {
            $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame
        }) else {
            throw StatusPresetIntentError.presetNotFound(name)
        }

        try StatusBarStore.shared.apply(preset.config) { line in
            NSLog("[Samae] [statusbar-intent] %@", line)
        }

        RespringBridge.request()

        return .result(
            dialog: "Applied \(preset.name)."
        )
    }
}

