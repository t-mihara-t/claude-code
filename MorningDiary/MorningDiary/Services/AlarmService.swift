import Foundation
import UserNotifications

class AlarmService: ObservableObject {
    static let shared = AlarmService()

    @Published var alarms: [AlarmSchedule] = []
    @Published var nextAlarmTime: String?

    private let storageKey = "saved_alarms"

    private init() {
        loadAlarms()
    }

    // MARK: - Alarm Management

    func addAlarm(_ alarm: AlarmSchedule) {
        alarms.append(alarm)
        saveAlarms()
        scheduleNotification(for: alarm)
        updateNextAlarmTime()
    }

    func updateAlarm(_ alarm: AlarmSchedule) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            cancelNotification(for: alarms[index])
            alarms[index] = alarm
            saveAlarms()
            if alarm.isEnabled {
                scheduleNotification(for: alarm)
            }
            updateNextAlarmTime()
        }
    }

    func deleteAlarm(_ alarm: AlarmSchedule) {
        cancelNotification(for: alarm)
        alarms.removeAll { $0.id == alarm.id }
        saveAlarms()
        updateNextAlarmTime()
    }

    func toggleAlarm(_ alarm: AlarmSchedule) {
        var updated = alarm
        updated.isEnabled.toggle()
        updateAlarm(updated)
    }

    // MARK: - Notifications

    private func scheduleNotification(for alarm: AlarmSchedule) {
        guard alarm.isEnabled else { return }

        if alarm.repeatDays.isEmpty {
            // One-time alarm
            scheduleOneTimeNotification(alarm: alarm)
        } else {
            // Repeating alarm for each day
            for day in alarm.repeatDays {
                scheduleRepeatingNotification(alarm: alarm, weekday: day)
            }
        }
    }

    private func scheduleOneTimeNotification(alarm: AlarmSchedule) {
        let content = UNMutableNotificationContent()
        content.title = "おはようございます"
        content.body = "朝日記を始めましょう！今日の気分はどうですか？"
        content.sound = .defaultCritical
        content.categoryIdentifier = "MORNING_ALARM"

        var dateComponents = DateComponents()
        dateComponents.hour = alarm.hour
        dateComponents.minute = alarm.minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)

        let request = UNNotificationRequest(
            identifier: "morning-alarm-\(alarm.id.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    private func scheduleRepeatingNotification(alarm: AlarmSchedule, weekday: Weekday) {
        let content = UNMutableNotificationContent()
        content.title = "おはようございます"
        content.body = "朝日記を始めましょう！今日の気分はどうですか？"
        content.sound = .defaultCritical
        content.categoryIdentifier = "MORNING_ALARM"

        var dateComponents = DateComponents()
        dateComponents.hour = alarm.hour
        dateComponents.minute = alarm.minute
        dateComponents.weekday = weekday.rawValue

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)

        let request = UNNotificationRequest(
            identifier: "morning-alarm-\(alarm.id.uuidString)-\(weekday.rawValue)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    private func cancelNotification(for alarm: AlarmSchedule) {
        var identifiers = ["morning-alarm-\(alarm.id.uuidString)"]
        for day in Weekday.allCases {
            identifiers.append("morning-alarm-\(alarm.id.uuidString)-\(day.rawValue)")
        }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    // MARK: - Persistence

    private func saveAlarms() {
        if let data = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadAlarms() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([AlarmSchedule].self, from: data)
        else { return }
        alarms = saved
        updateNextAlarmTime()
    }

    private func updateNextAlarmTime() {
        let enabledAlarms = alarms.filter { $0.isEnabled }
        guard !enabledAlarms.isEmpty else {
            nextAlarmTime = nil
            return
        }

        let now = Date()
        let calendar = Calendar.current
        let currentWeekday = Weekday(rawValue: calendar.component(.weekday, from: now))

        var nextDate: Date?

        for alarm in enabledAlarms {
            var components = DateComponents()
            components.hour = alarm.hour
            components.minute = alarm.minute

            if alarm.repeatDays.isEmpty {
                if let date = calendar.nextDate(after: now, matching: components, matchingPolicy: .nextTime) {
                    if nextDate == nil || date < nextDate! {
                        nextDate = date
                    }
                }
            } else {
                for day in alarm.repeatDays {
                    components.weekday = day.rawValue
                    if let date = calendar.nextDate(after: now, matching: components, matchingPolicy: .nextTime) {
                        if nextDate == nil || date < nextDate! {
                            nextDate = date
                        }
                    }
                }
            }
        }

        if let date = nextDate {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "ja_JP")
            formatter.dateFormat = "M/d(E) HH:mm"
            nextAlarmTime = formatter.string(from: date)
        }
    }
}
