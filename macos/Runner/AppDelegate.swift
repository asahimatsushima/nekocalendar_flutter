import Cocoa
import FlutterMacOS
import FirebaseCore  // ← ★追加！

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationDidFinishLaunching(_ notification: Notification) {
    FirebaseApp.configure()  // ← ★追加！

    super.applicationDidFinishLaunching(notification)
  }
}