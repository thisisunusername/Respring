import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = .black
        window.rootViewController = SpinnerViewController()
        window.makeKeyAndVisible()

        self.window = window
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // 回到前台时状态栏 / 小白条重新隐藏
        window?.rootViewController?.setNeedsStatusBarAppearanceUpdate()
        window?.rootViewController?.setNeedsUpdateOfHomeIndicatorAutoHidden()
    }
}