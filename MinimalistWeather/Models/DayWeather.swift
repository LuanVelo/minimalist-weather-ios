import Foundation

struct DayWeather {
    let condition: WeatherCondition
    let temperature: Double          // celsius
    let feelsLike: Double
    let high: Double
    let low: Double
    let precipitationChance: Double  // 0.0 a 1.0
    let cityName: String
    let isNight: Bool
    let fetchedAt: Date
}
