import ManagedSettings
import ManagedSettingsUI
import UIKit

// The screen someone sees when they open an app they chose to block.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        shield(for: application.localizedDisplayName)
    }

    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        shield(for: application.localizedDisplayName)
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        shield(for: webDomain.domain)
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        shield(for: webDomain.domain)
    }

    private func shield(for name: String?) -> ShieldConfiguration {
        let ink = UIColor(red: 0.15, green: 0.17, blue: 0.18, alpha: 1)
        let quiet = UIColor(red: 0.35, green: 0.39, blue: 0.40, alpha: 1)
        let forest = UIColor(red: 0.13, green: 0.40, blue: 0.30, alpha: 1)
        let state = BlockState.load()
        let app = name ?? "this app"
        let questions = state.questionsPerUnlock == 1 ? "one SAT question" : "\(state.questionsPerUnlock) SAT questions"
        // Without notification permission the shield can't hand over the question, so it says where to find it.
        let subtitle = state.notificationsAllowed == false
            ? "Open UnlockDrill and answer \(questions) to open \(app) for \(state.windowMinutes) minutes. Right or wrong, it counts, and you can skip."
            : "Tap below and UnlockDrill sends a notification. Tap it, answer \(questions), and \(app) opens for \(state.windowMinutes) minutes. Right or wrong, it counts, and you can skip."
        return ShieldConfiguration(
            backgroundBlurStyle: .systemUltraThinMaterialLight,
            backgroundColor: UIColor(red: 0.99, green: 0.99, blue: 0.98, alpha: 1),
            icon: UIImage(named: "ShieldMark"),
            title: .init(text: state.questionsPerUnlock == 1 ? "One question first" : "\(state.questionsPerUnlock) questions first", color: ink),
            subtitle: .init(text: subtitle, color: quiet),
            primaryButtonLabel: .init(text: state.notificationsAllowed == false ? "OK" : "Send my question", color: .white),
            primaryButtonBackgroundColor: forest,
            secondaryButtonLabel: state.notificationsAllowed == false ? nil : .init(text: "Close", color: forest)
        )
    }
}
