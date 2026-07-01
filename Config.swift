import Foundation

struct Config {
    /// Your Google Maps API Key
    /// Get it from: https://console.cloud.google.com/
    /// Required APIs: Maps SDK for iOS, Places API, Geocoding API
    static let googleMapsAPIKey = "YOUR_GOOGLE_MAPS_API_KEY_HERE"
    
    // App Configuration
    static let appName = "MelFood"
    static let defaultSearchRadius = 5000 // meters
    static let maxSearchResults = 20
    static let defaultMapZoom: Float = 15.0
}
