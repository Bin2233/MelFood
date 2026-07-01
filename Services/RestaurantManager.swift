import Foundation
import CoreLocation

class RestaurantManager: ObservableObject {
    @Published var restaurants: [Restaurant] = []
    @Published var selectedRestaurant: Restaurant?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var favorites: [Restaurant] = []
    
    private let googleMapsService = GoogleMapsService.shared
    private let userDefaults = UserDefaults.standard
    private let favoritesKey = "favoriteRestaurants"
    
    init() {
        loadFavorites()
    }
    
    // MARK: - Search Restaurants
    func searchRestaurants(latitude: Double, longitude: Double, radius: Int = 5000) {
        isLoading = true
        errorMessage = nil
        
        googleMapsService.searchNearbyRestaurants(
            latitude: latitude,
            longitude: longitude,
            radiusInMeters: radius
        ) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let restaurants):
                    self?.restaurants = restaurants
                    self?.errorMessage = nil
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    self?.restaurants = []
                }
            }
        }
    }
    
    // MARK: - Random Selection
    func selectRandomRestaurant() -> Restaurant? {
        guard !restaurants.isEmpty else {
            errorMessage = "没有找到餐厅"
            return nil
        }
        selectedRestaurant = restaurants.randomElement()
        return selectedRestaurant
    }
    
    func selectMultipleRandomRestaurants(count: Int) -> [Restaurant] {
        guard count > 0, !restaurants.isEmpty else { return [] }
        let shuffled = restaurants.shuffled()
        let selected = Array(shuffled.prefix(min(count, restaurants.count)))
        return selected
    }
    
    // MARK: - Favorites Management
    func toggleFavorite(for restaurant: Restaurant) {
        if let index = restaurants.firstIndex(where: { $0.id == restaurant.id }) {
            restaurants[index].isFavorite.toggle()
            
            if restaurants[index].isFavorite {
                favorites.append(restaurants[index])
            } else {
                favorites.removeAll { $0.id == restaurant.id }
            }
            
            saveFavorites()
        }
    }
    
    func addFavorite(_ restaurant: Restaurant) {
        if !favorites.contains(where: { $0.id == restaurant.id }) {
            var favRestaurant = restaurant
            favRestaurant.isFavorite = true
            favorites.append(favRestaurant)
            saveFavorites()
        }
    }
    
    func removeFavorite(_ restaurant: Restaurant) {
        favorites.removeAll { $0.id == restaurant.id }
        saveFavorites()
    }
    
    func isFavorite(_ restaurant: Restaurant) -> Bool {
        favorites.contains { $0.id == restaurant.id }
    }
    
    // MARK: - Persistence
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            userDefaults.set(encoded, forKey: favoritesKey)
        }
    }
    
    private func loadFavorites() {
        if let data = userDefaults.data(forKey: favoritesKey),
           let decoded = try? JSONDecoder().decode([Restaurant].self, from: data) {
            favorites = decoded
        }
    }
    
    // MARK: - Utilities
    func getRestaurantByPlaceId(_ placeId: String) -> Restaurant? {
        restaurants.first { $0.placeId == placeId }
    }
    
    func filterRestaurantsByRating(_ minimumRating: Double) -> [Restaurant] {
        restaurants.filter { $0.rating >= minimumRating }
    }
    
    func sortRestaurantsByDistance(from coordinate: CLLocationCoordinate2D) -> [Restaurant] {
        restaurants.sorted { r1, r2 in
            let distance1 = distance(from: coordinate, to: r1.coordinate)
            let distance2 = distance(from: coordinate, to: r2.coordinate)
            return distance1 < distance2
        }
    }
    
    private func distance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> CLLocationDistance {
        let from = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let to = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return from.distance(from: to)
    }
}
