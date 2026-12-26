import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var documents: IosDocuments?
  private var channels: [FlutterMethodChannel] = []

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    documents = IosDocuments(messenger: messenger)
    channels = [keepScreenOnChannel(messenger), powerSaveChannel(messenger)]
  }
}

/// Keeps the screen on while Dart asks for it (`lib/util/keep_screen_on.dart`).
private func keepScreenOnChannel(_ messenger: FlutterBinaryMessenger) -> FlutterMethodChannel {
  let channel = FlutterMethodChannel(
    name: "dev.animusstudio.alkion/keep-screen-on", binaryMessenger: messenger)
  channel.setMethodCallHandler { call, result in
    guard call.method == "setOn", let wanted = call.arguments as? Bool else {
      result(FlutterMethodNotImplemented)
      return
    }
    UIApplication.shared.isIdleTimerDisabled = wanted
    result(nil)
  }
  return channel
}

/// Tells Dart whether Low Power Mode is on (`lib/util/power_save.dart`).
private func powerSaveChannel(_ messenger: FlutterBinaryMessenger) -> FlutterMethodChannel {
  let channel = FlutterMethodChannel(
    name: "dev.animusstudio.alkion/power-save", binaryMessenger: messenger)
  channel.setMethodCallHandler { call, result in
    guard call.method == "isOn" else {
      result(FlutterMethodNotImplemented)
      return
    }
    result(ProcessInfo.processInfo.isLowPowerModeEnabled)
  }
  return channel
}
