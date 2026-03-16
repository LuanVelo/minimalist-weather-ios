import SwiftUI

// Placeholder da tela principal — será expandida na Fase 2
struct WeatherView: View {
    @EnvironmentObject var viewModel: WeatherViewModel

    var body: some View {
        ZStack {
            backgroundGradient

            if viewModel.isLoading {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
            } else if let weather = viewModel.weather {
                weatherContent(weather)
            } else if let error = viewModel.error {
                errorContent(error)
            }
        }
        .ignoresSafeArea()
        .task {
            await viewModel.loadWeather()
        }
    }

    @ViewBuilder
    private func weatherContent(_ weather: DayWeather) -> some View {
        VStack(spacing: 8) {
            Text(weather.cityName)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.white)
                .shadow(radius: 4)

            Spacer()

            Text("\(Int(weather.temperature.rounded()))°")
                .font(.system(size: 88, weight: .thin))
                .foregroundStyle(.white)
                .shadow(radius: 4)

            Text(weather.condition.displayName)
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(.white)
                .shadow(radius: 4)

            Spacer()

            HStack(spacing: 20) {
                Text("↑\(Int(weather.high.rounded()))°  ↓\(Int(weather.low.rounded()))°")
                Text("💧 \(Int(weather.precipitationChance * 100))%")
            }
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(.white.opacity(0.85))

            Text("Sensação \(Int(weather.feelsLike.rounded()))°")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.vertical, 60)
        .padding(.horizontal, 24)
    }

    @ViewBuilder
    private func errorContent(_ error: WeatherError) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 40))
                .foregroundStyle(.white)
            Text(error.localizedDescription ?? "Erro desconhecido")
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Tentar novamente") {
                Task { await viewModel.refresh() }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white, lineWidth: 1))
        }
    }

    private var backgroundGradient: some View {
        let colors = (viewModel.weather?.condition ?? .clearDay).backgroundColors
        return LinearGradient(
            colors: [colors.top, colors.bottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .animation(.easeInOut(duration: 1.0), value: viewModel.weather?.condition.rawValue)
    }
}

#Preview {
    WeatherView()
        .environmentObject(WeatherViewModel())
}
