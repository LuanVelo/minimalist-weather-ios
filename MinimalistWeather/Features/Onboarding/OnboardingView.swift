import SwiftUI

// Placeholder — será expandido na Fase 5
struct OnboardingView: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    @Binding var hasCompletedOnboarding: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0A1628"), Color(hex: "#1A2A4A")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                Image(systemName: "cloud.sun.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.white)

                VStack(spacing: 12) {
                    Text("Minimalist Weather")
                        .font(.system(size: 28, weight: .light))
                        .foregroundStyle(.white)

                    Text("O tempo do seu dia, sem complicação.")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                }

                Spacer()

                Button {
                    viewModel.locationService.requestPermission()
                    UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                    hasCompletedOnboarding = true
                } label: {
                    Text("Permitir localização")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
    }
}
