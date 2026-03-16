import SwiftUI

// Container de animações — será expandido na Fase 3
struct WeatherAnimationView: View {
    let condition: WeatherCondition

    var body: some View {
        // Placeholder: ícone SF Symbol por condição até as animações serem implementadas
        Image(systemName: systemImageName)
            .font(.system(size: 120, weight: .ultraLight))
            .foregroundStyle(.white.opacity(0.9))
            .shadow(radius: 8)
    }

    private var systemImageName: String {
        switch condition {
        case .clearDay:      return "sun.max"
        case .partlyCloudy:  return "cloud.sun"
        case .cloudy:        return "cloud"
        case .lightRain:     return "cloud.drizzle"
        case .heavyRain:     return "cloud.heavyrain"
        case .thunderstorm:  return "cloud.bolt.rain"
        case .foggy:         return "cloud.fog"
        case .clearNight:    return "moon.stars"
        case .cloudyNight:   return "cloud.moon"
        }
    }
}
