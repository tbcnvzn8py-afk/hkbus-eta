import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)   // 尺寸交给系统管理，避免手动设置导致黑边
        window.rootViewController = ViewController()
        self.window = window
        window.makeKeyAndVisible()
    }
}
