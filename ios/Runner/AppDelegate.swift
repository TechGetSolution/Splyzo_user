import CoreLocation
import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate,
  CLLocationManagerDelegate
{
  private let locationManager = CLLocationManager()
  private var pendingResult: FlutterResult?
  private var waitingForPermission = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    locationManager.delegate = self
    locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    // Google Maps API key hardcode nahi hai: Info.plist ke
    // GoogleMapsApiKey ($(GOOGLE_MAPS_API_KEY) build setting) se
    // aati hai. Key ios/Flutter/Debug.xcconfig aur Release.xcconfig
    // mein lagani hai, saath mein --dart-define=GOOGLE_MAPS_API_KEY
    // bhi dena hai. Key khali ho to provideAPIKey call hi nahi hota
    // aur app drawn-map fallback dikhati hai (crash nahi).
    if let mapsKey = Bundle.main.object(forInfoDictionaryKey: "GoogleMapsApiKey")
      as? String
    {
      let key = mapsKey.trimmingCharacters(in: .whitespacesAndNewlines)
      if !key.isEmpty && !key.hasPrefix("$(") {
        GMSServices.provideAPIKey(key)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: "com.splyzo.customer/location",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      switch call.method {
      case "checkPermission":
        result(self.permissionStatus())
      case "requestAndFetch":
        self.requestAndFetch(result: result)
      case "fetchCurrent":
        self.fetchCurrent(result: result)
      case "openAppSettings", "openLocationSettings":
        if let url = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(url)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func permissionStatus() -> String {
    if !CLLocationManager.locationServicesEnabled() { return "serviceOff" }
    switch locationManager.authorizationStatus {
    case .authorizedAlways, .authorizedWhenInUse:
      return "granted"
    case .denied, .restricted:
      return "deniedForever"
    case .notDetermined:
      return "denied"
    @unknown default:
      return "denied"
    }
  }

  private func requestAndFetch(result: @escaping FlutterResult) {
    let status = permissionStatus()
    if status == "granted" {
      fetchCurrent(result: result)
    } else if status == "denied" {
      pendingResult = result
      waitingForPermission = true
      locationManager.requestWhenInUseAuthorization()
    } else {
      result(["status": status])
    }
  }

  private func fetchCurrent(result: @escaping FlutterResult) {
    let status = permissionStatus()
    guard status == "granted" else {
      result(["status": status])
      return
    }
    pendingResult = result
    waitingForPermission = false
    locationManager.requestLocation()
    // 15 second mein location na mile to unavailable
    DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self] in
      guard let self = self, let pending = self.pendingResult,
        !self.waitingForPermission
      else { return }
      self.pendingResult = nil
      pending(["status": "unavailable"])
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard waitingForPermission, let result = pendingResult else { return }
    let status = permissionStatus()
    if status == "granted" {
      waitingForPermission = false
      pendingResult = nil
      fetchCurrent(result: result)
    } else if status != "denied" {
      waitingForPermission = false
      pendingResult = nil
      result(["status": status])
    }
  }

  func locationManager(
    _ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]
  ) {
    guard let result = pendingResult, let loc = locations.last else { return }
    pendingResult = nil
    let geocoder = CLGeocoder()
    geocoder.reverseGeocodeLocation(loc) { placemarks, _ in
      var label = ""
      if let p = placemarks?.first {
        let parts = [p.subLocality, p.locality].compactMap { $0 }
          .filter { !$0.isEmpty }
        label = parts.joined(separator: ", ")
        if label.isEmpty { label = p.name ?? "" }
      }
      result([
        "status": "granted",
        "latitude": loc.coordinate.latitude,
        "longitude": loc.coordinate.longitude,
        "label": label,
      ])
    }
  }

  func locationManager(
    _ manager: CLLocationManager, didFailWithError error: Error
  ) {
    guard let result = pendingResult, !waitingForPermission else { return }
    pendingResult = nil
    result(["status": "unavailable"])
  }
}
