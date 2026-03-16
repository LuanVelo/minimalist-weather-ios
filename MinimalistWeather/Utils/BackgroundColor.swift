import SwiftUI

// Helper para acessar as cores de fundo por condição de forma consistente
extension WeatherCondition {
    var backgroundGradient: LinearGradient {
        let (top, bottom) = backgroundColors
        return LinearGradient(
            colors: [top, bottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
