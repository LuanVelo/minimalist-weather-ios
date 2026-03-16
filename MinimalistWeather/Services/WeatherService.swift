import Foundation
import CoreLocation

// MARK: - Protocolo para abstração (permite trocar mock por real)

protocol WeatherServiceProtocol {
    func fetchTodayWeather(for location: CLLocation) async throws -> DayWeather
    func loadCachedWeather() -> DayWeather?
}

// MARK: - Serviço real com WeatherKit
// ⚠️  Requer conta Apple Developer paga ($99/ano) + capability WeatherKit ativa.
//     Para habilitar: descomentar este bloco, comentar MockWeatherService abaixo,
//     adicionar capability WeatherKit em Xcode > Signing & Capabilities,
//     e importar WeatherKit no topo deste arquivo.
//
// class WeatherService: WeatherServiceProtocol {
//     private let service = WeatherKit.WeatherService.shared
//
//     func fetchTodayWeather(for location: CLLocation) async throws -> DayWeather {
//         let (current, dailyForecast) = try await service.weather(
//             for: location,
//             including: .current, .daily
//         )
//         guard let today = dailyForecast.first else {
//             throw WeatherServiceError.noData
//         }
//         let condition = WeatherCondition(from: current.condition, isDaylight: current.isDaylight)
//         let cityName = UserDefaults.standard.string(forKey: "lastCityName") ?? ""
//         let dayWeather = DayWeather(
//             condition: condition,
//             temperature: current.temperature.converted(to: .celsius).value,
//             feelsLike: current.apparentTemperature.converted(to: .celsius).value,
//             high: today.highTemperature.converted(to: .celsius).value,
//             low: today.lowTemperature.converted(to: .celsius).value,
//             precipitationChance: today.precipitationChance,
//             cityName: cityName,
//             isNight: !current.isDaylight,
//             fetchedAt: Date()
//         )
//         cacheWeather(dayWeather)
//         return dayWeather
//     }
//
//     func loadCachedWeather() -> DayWeather? { ... }
// }

// MARK: - Mock (usado durante desenvolvimento sem conta Developer paga)

class WeatherService: WeatherServiceProtocol {

    func fetchTodayWeather(for location: CLLocation) async throws -> DayWeather {
        // Simula latência de rede
        try await Task.sleep(nanoseconds: 800_000_000)

        let cityName = UserDefaults.standard.string(forKey: "lastCityName") ?? "São Paulo"
        let hour = Calendar.current.component(.hour, from: Date())
        let isNight = hour < 6 || hour >= 20

        let dayWeather = DayWeather(
            condition: mockCondition(isNight: isNight),
            temperature: 24,
            feelsLike: 22,
            high: 28,
            low: 19,
            precipitationChance: 0.30,
            cityName: cityName,
            isNight: isNight,
            fetchedAt: Date()
        )

        cacheWeather(dayWeather)
        return dayWeather
    }

    func loadCachedWeather() -> DayWeather? {
        guard
            let data = UserDefaults.standard.data(forKey: "cachedWeather"),
            let cached = try? JSONDecoder().decode(CachedWeather.self, from: data)
        else { return nil }
        return cached.toDayWeather()
    }

    // Troca a condição mock a cada abertura para facilitar testar as animações
    private func mockCondition(isNight: Bool) -> WeatherCondition {
        if isNight { return .clearNight }
        let conditions: [WeatherCondition] = [
            .clearDay, .partlyCloudy, .cloudy,
            .lightRain, .heavyRain, .thunderstorm, .foggy
        ]
        let index = Calendar.current.component(.minute, from: Date()) % conditions.count
        return conditions[index]
    }

    private func cacheWeather(_ weather: DayWeather) {
        if let encoded = try? JSONEncoder().encode(CachedWeather(from: weather)) {
            UserDefaults.standard.set(encoded, forKey: "cachedWeather")
        }
    }
}

// MARK: - Erros

enum WeatherServiceError: LocalizedError {
    case noData

    var errorDescription: String? {
        switch self {
        case .noData: return "Não foi possível obter os dados meteorológicos."
        }
    }
}

// MARK: - Cache

private struct CachedWeather: Codable {
    let conditionRaw: String
    let temperature: Double
    let feelsLike: Double
    let high: Double
    let low: Double
    let precipitationChance: Double
    let cityName: String
    let isNight: Bool
    let fetchedAt: Date

    init(from dayWeather: DayWeather) {
        conditionRaw        = dayWeather.condition.rawValue
        temperature         = dayWeather.temperature
        feelsLike           = dayWeather.feelsLike
        high                = dayWeather.high
        low                 = dayWeather.low
        precipitationChance = dayWeather.precipitationChance
        cityName            = dayWeather.cityName
        isNight             = dayWeather.isNight
        fetchedAt           = dayWeather.fetchedAt
    }

    func toDayWeather() -> DayWeather {
        DayWeather(
            condition: WeatherCondition(rawValue: conditionRaw) ?? .clearDay,
            temperature: temperature,
            feelsLike: feelsLike,
            high: high,
            low: low,
            precipitationChance: precipitationChance,
            cityName: cityName,
            isNight: isNight,
            fetchedAt: fetchedAt
        )
    }
}
