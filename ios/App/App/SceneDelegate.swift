import UIKit
import SwiftUI
import Capacitor

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private let accountBridge = CAPBridgeViewController()

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        window = UIWindow(windowScene: windowScene)
        let store = TrailStore()
        #if DEBUG && targetEnvironment(simulator)
        if TrailStore.previewStory {
            window?.rootViewController = UIHostingController(rootView: MathStoryPreview(store: store))
            window?.makeKeyAndVisible()
            return
        }
        #endif
        accountBridge.loadViewIfNeeded()
        store.web = accountBridge.webView
        window?.rootViewController = UIHostingController(rootView: FieldHome(store: store, blocker: BlockStore()))
        window?.makeKeyAndVisible()

        SceneDelegateProxy.shared.scene(scene, willConnectTo: session, options: connectionOptions)
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        SceneDelegateProxy.shared.scene(scene, openURLContexts: URLContexts)
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        SceneDelegateProxy.shared.scene(scene, continue: userActivity)
    }
}
