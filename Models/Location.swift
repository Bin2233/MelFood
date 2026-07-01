import Foundation
import CoreLocation

struct UserLocation {
    let coordinate: CLLocationCoordinate2D
    let city: String
    let country: String
    
    init(latitude: Double, longitude: Double, city: String = "", country: String = "") {
        self.coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        self.city = city
        self.country = country
    }
}
