import Foundation

struct TemperatureFormatter {
    static func format(_ celsius: Double, useCelsius: Bool = true) -> String {
        if useCelsius {
            return "\(Int(celsius.rounded()))°C"
        } else {
            let fahrenheit = celsius * 9 / 5 + 32
            return "\(Int(fahrenheit.rounded()))°F"
        }
    }

    static func formatShort(_ celsius: Double, useCelsius: Bool = true) -> String {
        if useCelsius {
            return "\(Int(celsius.rounded()))°"
        } else {
            let fahrenheit = celsius * 9 / 5 + 32
            return "\(Int(fahrenheit.rounded()))°"
        }
    }
}
