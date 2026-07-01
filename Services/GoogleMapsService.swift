import Foundation
import CoreLocation

class GoogleMapsService {
    static let shared = GoogleMapsService()
    
    private let apiKey = Config.googleMapsAPIKey
    private let baseURL = "https://maps.googleapis.com/maps/api"
    
    enum APIError: LocalizedError {
        case invalidURL
        case invalidResponse
        case decodingError
        case networkError(Error)
        
        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "无效的URL"
            case .invalidResponse:
                return "服务器响应无效"
            case .decodingError:
                return "数据解析失败"
            case .networkError(let error):
                return "网络错误：\(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - Search Nearby Restaurants
    func searchNearbyRestaurants(
        latitude: Double,
        longitude: Double,
        radiusInMeters: Int = 5000,
        completion: @escaping (Result<[Restaurant], APIError>) -> Void
    ) {
        let urlString = "\(baseURL)/place/nearbysearch/json"
        var components = URLComponents(string: urlString)
        components?.queryItems = [
            URLQueryItem(name: "location", value: "\(latitude),\(longitude)"),
            URLQueryItem(name: "radius", value: String(radiusInMeters)),
            URLQueryItem(name: "type", value: "restaurant"),
            URLQueryItem(name: "key", value: apiKey)
        ]
        
        guard let url = components?.url else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url) { (result: Result<RestaurantSearchResult, APIError>) in
            switch result {
            case .success(let searchResult):
                completion(.success(searchResult.results))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // MARK: - Get Restaurant Details
    func getRestaurantDetails(
        placeId: String,
        completion: @escaping (Result<Restaurant, APIError>) -> Void
    ) {
        let urlString = "\(baseURL)/place/details/json"
        var components = URLComponents(string: urlString)
        components?.queryItems = [
            URLQueryItem(name: "place_id", value: placeId),
            URLQueryItem(name: "fields", value: "formatted_address,international_phone_number,website,rating,user_ratings_total,geometry"),
            URLQueryItem(name: "key", value: apiKey)
        ]
        
        guard let url = components?.url else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url) { (result: Result<RestaurantDetailsResponse, APIError>) in
            switch result {
            case .success(let response):
                completion(.success(response.result))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // MARK: - Nearby Search with Pagination
    func searchNearbyRestaurantsWithPagination(
        latitude: Double,
        longitude: Double,
        pageToken: String? = nil,
        radiusInMeters: Int = 5000,
        completion: @escaping (Result<(restaurants: [Restaurant], nextPageToken: String?), APIError>) -> Void
    ) {
        let urlString = "\(baseURL)/place/nearbysearch/json"
        var components = URLComponents(string: urlString)
        
        var queryItems = [
            URLQueryItem(name: "location", value: "\(latitude),\(longitude)"),
            URLQueryItem(name: "radius", value: String(radiusInMeters)),
            URLQueryItem(name: "type", value: "restaurant"),
            URLQueryItem(name: "key", value: apiKey)
        ]
        
        if let pageToken = pageToken {
            queryItems.append(URLQueryItem(name: "page_token", value: pageToken))
        }
        
        components?.queryItems = queryItems
        
        guard let url = components?.url else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url) { (result: Result<RestaurantSearchResult, APIError>) in
            switch result {
            case .success(let searchResult):
                completion(.success((searchResult.results, searchResult.nextPageToken)))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // MARK: - Geocode
    func geocodeAddress(
        address: String,
        completion: @escaping (Result<CLLocationCoordinate2D, APIError>) -> Void
    ) {
        let urlString = "\(baseURL)/geocode/json"
        var components = URLComponents(string: urlString)
        components?.queryItems = [
            URLQueryItem(name: "address", value: address),
            URLQueryItem(name: "key", value: apiKey)
        ]
        
        guard let url = components?.url else {
            completion(.failure(.invalidURL))
            return
        }
        
        performRequest(url: url) { (result: Result<GeocodeResponse, APIError>) in
            switch result {
            case .success(let response):
                if let location = response.results.first?.geometry.location {
                    completion(.success(CLLocationCoordinate2D(latitude: location.lat, longitude: location.lng)))
                } else {
                    completion(.failure(.invalidResponse))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // MARK: - Private Helper Methods
    private func performRequest<T: Decodable>(
        url: URL,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.networkError(error)))
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.invalidResponse))
                }
                return
            }
            
            do {
                let decoder = JSONDecoder()
                let result = try decoder.decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(result))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError))
                }
            }
        }.resume()
    }
}

// MARK: - Response Models
struct RestaurantDetailsResponse: Decodable {
    let result: Restaurant
}

struct GeocodeResponse: Decodable {
    let results: [GeocodeResult]
}

struct GeocodeResult: Decodable {
    let geometry: Geometry
}

struct Geometry: Decodable {
    let location: Location
}

struct Location: Decodable {
    let lat: Double
    let lng: Double
}
