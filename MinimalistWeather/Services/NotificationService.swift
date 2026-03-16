import Foundation
import UserNotifications

class NotificationService {
    func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    func scheduleDailyNotification(at hour: Int, minute: Int) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["dailyWeather"])

        let content = UNMutableNotificationContent()
        content.title = "Bom dia!"
        content.body = "Confira como vai ser o dia hoje."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )

        let request = UNNotificationRequest(
            identifier: "dailyWeather",
            content: content,
            trigger: trigger
        )

        do {
            try await center.add(request)
        } catch {
            print("Erro ao agendar notificação: \(error.localizedDescription)")
        }
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
