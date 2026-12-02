import UIKit
import AppTrackingTransparency
import Flutter
import YandexMapsMobile
import flutter_config_plus


@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        guard let apiKey: String = flutter_config_plus.FlutterConfigPlusPlugin.env(for: "YA_MAP_API_KEY") else {
            print("fail api key")
            return false
        }
        YMKMapKit.setApiKey(apiKey)
        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
    
}
