import SwiftUI

enum WeatherCondition {
    case clearDay
    case partlyCloudy
    case cloudy
    case lightRain
    case heavyRain
    case thunderstorm
    case foggy
    case clearNight
    case cloudyNight

    // Inicializador a partir do WeatherKit — disponível apenas com conta Developer paga.
    // Descomente ao integrar WeatherKit:
    //
    // import WeatherKit
    // init(from weatherCondition: WeatherKit.WeatherCondition, isDaylight: Bool) {
    //     guard isDaylight else {
    //         switch weatherCondition {
    //         case .clear, .mostlyClear: self = .clearNight
    //         default:                   self = .cloudyNight
    //         }
    //         return
    //     }
    //     switch weatherCondition {
    //     case .clear, .mostlyClear:                                      self = .clearDay
    //     case .partlyCloudy, .mostlyCloudy:                              self = .partlyCloudy
    //     case .cloudy, .overcast:                                        self = .cloudy
    //     case .drizzle, .scatteredShowers, .isolatedThundershowers:      self = .lightRain
    //     case .rain, .heavyRain, .sunShowers:                            self = .heavyRain
    //     case .thunderstorms, .strongStorms, .isolatedThunderstorms:     self = .thunderstorm
    //     case .foggy, .haze, .smoky, .blowingDust:                       self = .foggy
    //     default:                                                        self = .clearDay
    //     }
    // }

    var backgroundColors: (top: Color, bottom: Color) {
        switch self {
        case .clearDay:
            return (Color(hex: "#87CEEB"), Color(hex: "#FFF4B8"))
        case .partlyCloudy:
            return (Color(hex: "#7BA7BC"), Color(hex: "#B8C8D4"))
        case .cloudy:
            return (Color(hex: "#8090A0"), Color(hex: "#A8B4BC"))
        case .lightRain:
            return (Color(hex: "#4A6B8A"), Color(hex: "#6B8A9C"))
        case .heavyRain, .thunderstorm:
            return (Color(hex: "#2C3E50"), Color(hex: "#4A5568"))
        case .foggy:
            return (Color(hex: "#C8C0B4"), Color(hex: "#D8D0C8"))
        case .clearNight:
            return (Color(hex: "#0A1628"), Color(hex: "#1A2A4A"))
        case .cloudyNight:
            return (Color(hex: "#1A2030"), Color(hex: "#2A3040"))
        }
    }

    var displayName: String {
        switch self {
        case .clearDay:       return "Sol"
        case .partlyCloudy:   return "Parcialmente nublado"
        case .cloudy:         return "Nublado"
        case .lightRain:      return "Chuva leve"
        case .heavyRain:      return "Chuva forte"
        case .thunderstorm:   return "Tempestade"
        case .foggy:          return "Névoa"
        case .clearNight:     return "Noite limpa"
        case .cloudyNight:    return "Noite nublada"
        }
    }

    var rawValue: String {
        switch self {
        case .clearDay:     return "clearDay"
        case .partlyCloudy: return "partlyCloudy"
        case .cloudy:       return "cloudy"
        case .lightRain:    return "lightRain"
        case .heavyRain:    return "heavyRain"
        case .thunderstorm: return "thunderstorm"
        case .foggy:        return "foggy"
        case .clearNight:   return "clearNight"
        case .cloudyNight:  return "cloudyNight"
        }
    }

    init?(rawValue: String) {
        switch rawValue {
        case "clearDay":     self = .clearDay
        case "partlyCloudy": self = .partlyCloudy
        case "cloudy":       self = .cloudy
        case "lightRain":    self = .lightRain
        case "heavyRain":    self = .heavyRain
        case "thunderstorm": self = .thunderstorm
        case "foggy":        self = .foggy
        case "clearNight":   self = .clearNight
        case "cloudyNight":  self = .cloudyNight
        default:             return nil
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
