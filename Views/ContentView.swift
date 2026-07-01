import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var restaurantManager = RestaurantManager()
    @StateObject private var locationService = LocationService()
    @State private var showingDetail = false
    @State private var searchRadius = 5000
    
    var body: some View {
        ZStack {
            TabView {
                // Random Selection Tab
                randomSelectionView
                    .tabItem {
                        Label("随机选择", systemImage: "dice.fill")
                    }
                
                // Nearby Restaurants Tab
                nearbyRestaurantsView
                    .tabItem {
                        Label("附近餐厅", systemImage: "map.fill")
                    }
                
                // Favorites Tab
                favoritesView
                    .tabItem {
                        Label("收藏", systemImage: "heart.fill")
                    }
            }
        }
        .onAppear {
            locationService.requestLocationPermission()
        }
    }
    
    // MARK: - Random Selection View
    private var randomSelectionView: some View {
        NavigationView {
            VStack(spacing: 20) {
                if let selected = restaurantManager.selectedRestaurant {
                    restaurantCard(selected)
                        .transition(.scale)
                } else {
                    Image(systemName: "dice.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                        .padding()
                    
                    Text("点击下方按钮随机选择一家餐厅")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                HStack(spacing: 15) {
                    Button(action: {
                        if let location = locationService.userLocation {
                            restaurantManager.searchRestaurants(
                                latitude: location.latitude,
                                longitude: location.longitude,
                                radius: searchRadius
                            )
                        }
                    }) {
                        Label("搜索", systemImage: "magnifyingglass")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    
                    Button(action: {
                        withAnimation {
                            _ = restaurantManager.selectRandomRestaurant()
                        }
                    }) {
                        Label("随机", systemImage: "dice.fill")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .cornerRadius(10)
                    }
                    .disabled(restaurantManager.restaurants.isEmpty)
                }
                .padding()
                
                VStack(alignment: .leading) {
                    Text("搜索范围")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    Slider(value: Binding(
                        get: { Double(searchRadius) },
                        set: { searchRadius = Int($0) }
                    ), in: 1000...15000, step: 500)
                    Text("\(searchRadius / 1000) km")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding()
            }
            .navigationTitle("MelFood")
        }
    }
    
    // MARK: - Nearby Restaurants View
    private var nearbyRestaurantsView: some View {
        NavigationView {
            VStack {
                if restaurantManager.isLoading {
                    ProgressView()
                        .padding()
                } else if restaurantManager.restaurants.isEmpty {
                    VStack {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("还没有搜索过餐厅")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Button(action: {
                            if let location = locationService.userLocation {
                                restaurantManager.searchRestaurants(
                                    latitude: location.latitude,
                                    longitude: location.longitude,
                                    radius: searchRadius
                                )
                            }
                        }) {
                            Label("开始搜索", systemImage: "magnifyingglass")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                        .padding()
                    }
                } else {
                    List {
                        ForEach(restaurantManager.restaurants) { restaurant in
                            restaurantRow(restaurant)
                        }
                    }
                }
            }
            .navigationTitle("附近餐厅 (\(restaurantManager.restaurants.count))")
        }
    }
    
    // MARK: - Favorites View
    private var favoritesView: some View {
        NavigationView {
            VStack {
                if restaurantManager.favorites.isEmpty {
                    VStack {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("还没有收藏餐厅")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                } else {
                    List {
                        ForEach(restaurantManager.favorites) { restaurant in
                            restaurantRow(restaurant)
                        }
                        .onDelete { indices in
                            for index in indices {
                                restaurantManager.removeFavorite(restaurantManager.favorites[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle("收藏 (\(restaurantManager.favorites.count))")
        }
    }
    
    // MARK: - Helper Views
    private func restaurantCard(_ restaurant: Restaurant) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(restaurant.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .lineLimit(2)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(restaurant.displayRating)
                            .font(.headline)
                        Text("(\(restaurant.reviewCount))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                Button(action: {
                    restaurantManager.toggleFavorite(for: restaurant)
                }) {
                    Image(systemName: restaurantManager.isFavorite(restaurant) ? "heart.fill" : "heart")
                        .font(.title2)
                        .foregroundColor(.red)
                }
            }
            
            Text(restaurant.address)
                .font(.caption)
                .foregroundColor(.gray)
                .lineLimit(2)
            
            if let phone = restaurant.phoneNumber {
                HStack(spacing: 8) {
                    Image(systemName: "phone.fill")
                        .foregroundColor(.blue)
                    Text(phone)
                        .font(.caption)
                }
            }
            
            if let website = restaurant.website {
                HStack(spacing: 8) {
                    Image(systemName: "globe")
                        .foregroundColor(.blue)
                    Text(website)
                        .font(.caption)
                        .lineLimit(1)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 4)
        .padding()
    }
    
    private func restaurantRow(_ restaurant: Restaurant) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(restaurant.name)
                    .font(.headline)
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                    Text(restaurant.displayRating)
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text("(\(restaurant.reviewCount))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                
                Text(restaurant.address)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Button(action: {
                restaurantManager.toggleFavorite(for: restaurant)
            }) {
                Image(systemName: restaurantManager.isFavorite(restaurant) ? "heart.fill" : "heart")
                    .foregroundColor(.red)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
