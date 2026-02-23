import SwiftUI

struct AlarmSettingsView: View {
    @StateObject private var alarmService = AlarmService.shared
    @State private var showAddAlarm = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if alarmService.alarms.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "alarm")
                                .font(.system(size: 36))
                                .foregroundStyle(.gray)
                            Text("アラームを追加して\n毎朝の日記習慣を始めましょう")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                    } else {
                        ForEach(alarmService.alarms) { alarm in
                            AlarmRow(alarm: alarm)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                alarmService.deleteAlarm(alarmService.alarms[index])
                            }
                        }
                    }
                } header: {
                    Text("朝日記アラーム")
                } footer: {
                    Text("設定した時刻に通知が届き、朝日記フローが開始されます。\niOSの標準アラームとは別に動作します。")
                }

                Section {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.blue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("iOSアラームとの連携について")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("iOSのショートカットAppで「アラーム停止時」に本アプリを起動するオートメーションを設定すると、標準アラームと連動できます。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("アラーム")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddAlarm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddAlarm) {
                AddAlarmView()
            }
        }
    }
}

struct AlarmRow: View {
    let alarm: AlarmSchedule
    @StateObject private var alarmService = AlarmService.shared

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(alarm.timeString)
                    .font(.system(size: 36, weight: .light, design: .rounded))

                HStack(spacing: 4) {
                    Text(alarm.label)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if !alarm.repeatDays.isEmpty {
                        Text(repeatDaysString)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
            }

            Spacer()

            Toggle("", isOn: Binding(
                get: { alarm.isEnabled },
                set: { _ in alarmService.toggleAlarm(alarm) }
            ))
        }
        .padding(.vertical, 4)
    }

    private var repeatDaysString: String {
        if alarm.repeatDays.count == 7 {
            return "毎日"
        } else if alarm.repeatDays == Set([.monday, .tuesday, .wednesday, .thursday, .friday]) {
            return "平日"
        } else if alarm.repeatDays == Set([.saturday, .sunday]) {
            return "週末"
        } else {
            return alarm.repeatDays.sorted().map { $0.shortName }.joined(separator: " ")
        }
    }
}

struct AddAlarmView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var alarmService = AlarmService.shared

    @State private var selectedHour = 7
    @State private var selectedMinute = 0
    @State private var selectedDays: Set<Weekday> = Set(Weekday.allCases)
    @State private var label = "朝日記アラーム"

    var body: some View {
        NavigationStack {
            Form {
                Section("時間") {
                    HStack {
                        Picker("時", selection: $selectedHour) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text("\(hour)時").tag(hour)
                            }
                        }
                        .pickerStyle(.wheel)

                        Picker("分", selection: $selectedMinute) {
                            ForEach(0..<60, id: \.self) { minute in
                                Text(String(format: "%02d分", minute)).tag(minute)
                            }
                        }
                        .pickerStyle(.wheel)
                    }
                    .frame(height: 150)
                }

                Section("繰り返し") {
                    ForEach(Weekday.allCases, id: \.self) { day in
                        Toggle(day.shortName, isOn: Binding(
                            get: { selectedDays.contains(day) },
                            set: { isOn in
                                if isOn {
                                    selectedDays.insert(day)
                                } else {
                                    selectedDays.remove(day)
                                }
                            }
                        ))
                    }
                }

                Section("ラベル") {
                    TextField("アラーム名", text: $label)
                }
            }
            .navigationTitle("アラーム追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let alarm = AlarmSchedule(
                            hour: selectedHour,
                            minute: selectedMinute,
                            repeatDays: selectedDays,
                            label: label
                        )
                        alarmService.addAlarm(alarm)
                        dismiss()
                    }
                }
            }
        }
    }
}
