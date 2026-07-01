import Foundation
import CoreLocation

struct Restaurant: Identifiable, Codable {
    let id: String
    let name: String
    let address: String
    let phoneNumber: String?
    let website: String?
    let rating: Double
    let reviewCount: Int
    let latitude: Double
    let longitude: Double
    let placeId: String
    var isFavorite: Bool = false
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var displayRating: String {
        String(format: "%.1f", rating)
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case address = "formattedAddress"
        case phoneNumber = "internationalPhoneNumber"
        case website
        case rating
        case reviewCount = "userRatingsTotal"
        case latitude = "lat"
        case longitude = "lng"
        case placeId
        case isFavorite
    }
}

struct RestaurantSearchResult: Decodable {
    let results: [Restaurant]
    let nextPageToken: String?
    
    enum CodingKeys: String, CodingKey {
        case results
        case nextPageToken = "next_page_token"
    }
}
