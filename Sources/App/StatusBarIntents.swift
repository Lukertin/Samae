
import AppIntents
import Foundation

struct ApplyStatusPresetIntent: AppIntent {
    static var title: LocalizedStringResource = "Apply Status Bar Preset"
    static var description = IntentDescription("Apply a saved Samae status bar preset.")

    @Parameter(title: "Preset Name")
    var presetName: String

    func perform() async throws -> some IntentResult {
        return .result()
    }
}
