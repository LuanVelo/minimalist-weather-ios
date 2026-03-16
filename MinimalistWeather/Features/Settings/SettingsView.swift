import SwiftUI

// Placeholder — será expandido na Fase 5
struct SettingsView: View {
    @AppStorage("temperatureUnit") private var useCelsius = true
    @AppStorage("notificationHour") private var notificationHour = 7
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true

    private let notificationService = NotificationService()

    var body: some View {
        NavigationStack {
            Form {
                Section("Temperatura") {
                    Picker("Unidade", selection: $useCelsius) {
                        Text("°C").tag(true)
                        Text("°F").tag(false)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Notificações") {
                    Toggle("Notificação diária", isOn: $notificationsEnabled)
                        .onChange(of: notificationsEnabled) { _, enabled in
                            Task {
                                if enabled {
                                    await notificationService.scheduleDailyNotification(
                                        at: notificationHour,
                                        minute: 0
                                    )
                                } else {
                                    notificationService.cancelAllNotifications()
                                }
                            }
                        }

                    if notificationsEnabled {
                        Stepper("Horário: \(notificationHour)h", value: $notificationHour, in: 0...23)
                            .onChange(of: notificationHour) { _, hour in
                                Task {
                                    await notificationService.scheduleDailyNotification(
                                        at: hour,
                                        minute: 0
                                    )
                                }
                            }
                    }
                }
            }
            .navigationTitle("Configurações")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
