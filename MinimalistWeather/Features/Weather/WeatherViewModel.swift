import Foundation
import CoreLocation

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var weather: DayWeather?
    @Published var isLoading: Bool = false
    @Published var error: WeatherError?

    private let weatherService: WeatherService
    let locationService: LocationService

    init(weatherService: WeatherService? = nil, locationService: LocationService? = nil) {
        let ws = weatherService ?? WeatherService()
        let ls = locationService ?? LocationService()
        self.weatherService = ws
        self.locationService = ls
        self.weather = ws.loadCachedWeather()
    }

    func loadWeather() async {
        let status = locationService.authorizationStatus
        guard status == .authorizedWhenInUse || status == .authorizedAlways else {
            error = .locationDenied
            return
        }

        isLoading = true
        error = nil

        locationService.requestOneTimeLocation()

        // Aguarda localização com timeout de 10s
        var attempts = 0
        while locationService.location == nil && attempts < 20 {
            try? await Task.sleep(nanoseconds: 500_000_000)
            attempts += 1
        }

        guard let location = locationService.location else {
            isLoading = false
            error = .weatherUnavailable
            return
        }

        do {
            var result = try await weatherService.fetchTodayWeather(for: location)
            // Injeta nome da cidade resolvido pelo geocoder
            if !locationService.cityName.isEmpty {
                result = DayWeather(
                    condition: result.condition,
                    temperature: result.temperature,
                    feelsLike: result.feelsLike,
                    high: result.high,
                    low: result.low,
                    precipitationChance: result.precipitationChance,
                    cityName: locationService.cityName,
                    isNight: result.isNight,
                    fetchedAt: result.fetchedAt
                )
            }
            weather = result
        } catch {
            self.error = .weatherUnavailable
        }

        isLoading = false
    }

    func refresh() async {
        await loadWeather()
    }
}

enum WeatherError: LocalizedError {
    case locationDenied
    case weatherUnavailable
    case networkError

    var errorDescription: String? {
        switch self {
        case .locationDenied:
            return "Permissão de localização negada. Ative nas configurações."
        case .weatherUnavailable:
            return "Não foi possível obter as informações do tempo."
        case .networkError:
            return "Sem conexão com a internet."
        }
    }
}
