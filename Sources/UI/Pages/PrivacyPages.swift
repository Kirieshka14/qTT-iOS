import SwiftUI

struct GhostPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared

    var body: some View {
        QTTSubPageShell(title: "Режим призрака") {
            QTTCleanCard {
                QTTToggleRow(
                    icon: "eye.slash.fill",
                    title: "Включить режим призрака",
                    subtitle: "Главный переключатель скрытия активности",
                    isOn: store.boolBinding("ghost", default: false)
                )
            }

            QTTSectionHeader(title: "Что скрывать")
            QTTCleanCard {
                QTTToggleRow(icon: "circle.fill", title: "Скрыть статус «В сети»", isOn: store.boolBinding("ghost_online", default: true))
                QTTToggleRow(icon: "checkmark.message.fill", title: "Не отправлять «Прочитано»", isOn: store.boolBinding("ghost_read", default: true))
                QTTToggleRow(icon: "ellipsis.bubble.fill", title: "Скрыть «Печатает...»", isOn: store.boolBinding("ghost_typing", default: true))
                QTTToggleRow(icon: "circle.dashed", title: "Анонимный просмотр историй", isOn: store.boolBinding("ghost_stories", default: true))
                QTTToggleRow(icon: "person.crop.circle.badge.questionmark", title: "Скрыть просмотр профилей", isOn: store.boolBinding("ghost_profiles", default: true))
            }
        }
    }
}

struct RecalledPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared

    var body: some View {
        QTTSubPageShell(title: "Удаленные сообщения") {
            QTTCleanCard {
                QTTToggleRow(
                    icon: "trash.slash.fill",
                    title: "Сохранять удалённые сообщения",
                    subtitle: "Блокирует удаление сообщений собеседником в личных чатах",
                    isOn: store.boolBinding("recalled_enabled", default: true)
                )
                QTTToggleRow(
                    icon: "tag.fill",
                    title: "Помечать меткой «[Удалено]»",
                    isOn: store.boolBinding("recalled_show_tag", default: true)
                )
            }
        }
    }
}
