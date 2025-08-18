import Flutter
import UIKit
import GoogleSignIn
import FirebaseCore

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    // Configure Firebase first
    FirebaseApp.configure()
    
    // Debug: Print the GoogleService-Info.plist path and contents
    if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") {
      print("GoogleService-Info.plist found at: \(path)")
      if let plist = NSDictionary(contentsOfFile: path) {
        print("PROJECT_ID: \(plist["PROJECT_ID"] ?? "Not found")")
        print("CLIENT_ID: \(plist["CLIENT_ID"] ?? "Not found")")
        print("BUNDLE_ID: \(plist["BUNDLE_ID"] ?? "Not found")")
        
        // Configure Google Sign-In with the client ID from the plist
        if let clientId = plist["CLIENT_ID"] as? String {
          GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientId)
          print("Google Sign-In configured with CLIENT_ID: \(clientId)")
        }
      }
    } else {
      print("ERROR: GoogleService-Info.plist NOT found!")
    }
    
    // Print Firebase configuration
    if let app = FirebaseApp.app() {
      print("Firebase configured successfully")
      print("Firebase Project ID: \(app.options.projectID ?? "Unknown")")
    }
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  // Handle URL schemes for Google Sign-In
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey : Any] = [:]
  ) -> Bool {
    return GIDSignIn.sharedInstance.handle(url)
  }
}