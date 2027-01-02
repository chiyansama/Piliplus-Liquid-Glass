import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    application.applicationSupportsShakeToEdit = false // Disable shake to undo
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PipPlugin") {
      PipPlugin.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "GlassTabBar") {
      registrar.register(
        GlassTabBarFactory(messenger: registrar.messenger()), withId: "piliplus/glass_tab_bar")
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "GlassCapsule") {
      registrar.register(GlassCapsuleFactory(), withId: "piliplus/glass_capsule")
    }
  }
}

// MARK: - 原生底栏（iOS 26 起系统自带液态玻璃）

final class GlassTabBarFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    GlassTabBarView(
      frame: frame, viewId: viewId, args: args as? [String: Any] ?? [:], messenger: messenger)
  }
}

final class GlassTabBarView: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let container: UIView
  private let tabBar = UITabBar()
  private let channel: FlutterMethodChannel

  init(frame: CGRect, viewId: Int64, args: [String: Any], messenger: FlutterBinaryMessenger) {
    container = UIView(frame: frame)
    channel = FlutterMethodChannel(
      name: "piliplus/glass_tab_bar/\(viewId)", binaryMessenger: messenger)
    super.init()

    container.backgroundColor = .clear
    tabBar.delegate = self
    tabBar.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(tabBar)
    NSLayoutConstraint.activate([
      tabBar.leadingAnchor.constraint(equalTo: container.leadingAnchor),
      tabBar.trailingAnchor.constraint(equalTo: container.trailingAnchor),
      tabBar.bottomAnchor.constraint(equalTo: container.bottomAnchor),
    ])
    update(args)

    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "update", let state = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.update(state)
      result(nil)
    }
  }

  func view() -> UIView { container }

  private func update(_ state: [String: Any]) {
    let items = state["items"] as? [[String: Any]] ?? []
    if tabBar.items?.count != items.count {
      tabBar.items = items.enumerated().map { index, item in
        UITabBarItem(
          title: item["label"] as? String,
          image: UIImage(systemName: item["icon"] as? String ?? "circle"),
          tag: index)
      }
    }
    for (index, item) in items.enumerated() {
      tabBar.items?[index].badgeValue = item["badge"] as? String
    }
    if let selected = state["selected"] as? Int, let list = tabBar.items,
      list.indices.contains(selected)
    {
      tabBar.selectedItem = list[selected]
    }
    container.overrideUserInterfaceStyle = (state["dark"] as? Bool ?? false) ? .dark : .light
    if let argb = (state["tint"] as? NSNumber)?.int64Value {
      tabBar.tintColor = UIColor(
        red: CGFloat((argb >> 16) & 0xFF) / 255,
        green: CGFloat((argb >> 8) & 0xFF) / 255,
        blue: CGFloat(argb & 0xFF) / 255,
        alpha: 1)
    }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    channel.invokeMethod("select", arguments: item.tag)
  }
}

// MARK: - 原生玻璃胶囊（侧边栏底板，内容和点击都在 Flutter 一侧）

final class GlassCapsuleFactory: NSObject, FlutterPlatformViewFactory {
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?)
    -> FlutterPlatformView
  {
    GlassCapsuleView(frame: frame, dark: (args as? [String: Any])?["dark"] as? Bool ?? false)
  }
}

final class GlassCapsuleView: NSObject, FlutterPlatformView {
  private let effectView = UIVisualEffectView()

  init(frame: CGRect, dark: Bool) {
    super.init()
    effectView.frame = frame
    effectView.isUserInteractionEnabled = false
    effectView.overrideUserInterfaceStyle = dark ? .dark : .light
    // UIGlassEffect 需要 Xcode 26 及以上的 SDK
    #if compiler(>=6.2)
      if #available(iOS 26.0, *) {
        effectView.effect = UIGlassEffect(style: .clear)
        effectView.cornerConfiguration = .capsule()
      }
    #endif
  }

  func view() -> UIView { effectView }
}
