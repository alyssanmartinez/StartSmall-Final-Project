//  SceneDelegate.swift
//  StartSmall

import UIKit
import SwiftUI

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    
    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        // For Milestone 2, I am using SwiftUI instead of UIKit.
        // I am keeping my original UIKit screens from Milestone 1.

        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        // Create the window for my SwiftUI interface.
        let window = UIWindow(windowScene: windowScene)

        // StartSmallRootView is the main screen of my SwiftUI app.
        let swiftUIView = StartSmallRootView()

        // UIHostingController allows SwiftUI to work in my
        // existing UIKit application.
        window.rootViewController = UIHostingController(
            rootView: swiftUIView
        )

        // Display the SwiftUI version when the app starts.
        self.window = window
        window.makeKeyAndVisible()
    }


    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

