import SwiftUI

struct StreaksPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared
    @State private var recipientInput = ""

    var body: some View {
        QTTSubPageShell(title: "Автопродление") {
            QTTCleanCard {
                QTTToggleRow(
                    icon: "flame.fill",
                    title: "Автопродление огоньков (Streaks)",
                    subtitle: "Отправляет не более одного стикера в день, когда приложение открыто",
                    isOn: store.boolBinding("streaks_enabled", default: false)
                )
                QTTToggleRow(
                    icon: "sparkles",
                    title: "Визуальные фейк-огоньки (FakeStreaks)",
                    isOn: store.boolBinding("streaks_fake", default: false)
                )
            }

            QTTSectionHeader(title: "Параметры отправки")
            QTTCleanCard {
                VStack(alignment: .leading, spacing: 12) {
                    TextField("ID стикера (или эмодзи для отправки)", text: store.stringBinding("streaks_sticker_id", default: "🔥"))
                        .textFieldStyle(.roundedBorder)

                    HStack {
                        TextField("Добавить @username получателя", text: $recipientInput)
                            .textFieldStyle(.roundedBorder)
                        Button("Добавить") {
                            let u = recipientInput.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !u.isEmpty else { return }
                            var arr = QTTPrefs.shared().stringArray(forKey: "streaks_recipients")
                            if !arr.contains(u) {
                                arr.append(u)
                                QTTPrefs.shared().setStringArray(arr, forKey: "streaks_recipients")
                            }
                            recipientInput = ""
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(store.accentColor)
                    }

                    let recipients = QTTPrefs.shared().stringArray(forKey: "streaks_recipients")
                    if recipients.isEmpty {
                        Text("Если список пуст — продлеваются все затухающие огоньки.")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(recipients, id: \.self) { rec in
                            HStack {
                                Text(rec).font(.system(size: 14))
                                Spacer()
                                Button {
                                    var arr = QTTPrefs.shared().stringArray(forKey: "streaks_recipients")
                                    arr.removeAll { $0 == rec }
                                    QTTPrefs.shared().setStringArray(arr, forKey: "streaks_recipients")
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
    }
}
