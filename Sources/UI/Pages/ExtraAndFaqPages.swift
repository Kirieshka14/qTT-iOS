import SwiftUI

struct ExtraPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared
    @Binding var path: [QTTDestination]
    @State private var importText = ""
    @State private var showImport = false
    @State private var showResetConfirm = false

    var body: some View {
        QTTSubPageShell(title: "Дополнительно") {
            QTTCleanCard {
                QTTNavRow(icon: "rosette", title: "Бейджи и промокоды") { path.append(.badges) }
                QTTNavRow(icon: "sparkles", title: "Прыгающие персонажи") { path.append(.mascots) }
                QTTNavRow(icon: "square.stack.3d.up.fill", title: "Стиль оформления") { path.append(.style) }
            }

            QTTCleanCard {
                QTTNavRow(icon: "play.circle.fill", title: "Видео, плеер и загрузки") { path.append(.feed) }
                QTTNavRow(icon: "cpu.fill", title: "Память и диагностика (AWE Dump)") { path.append(.memory) }
            }

            QTTSectionHeader(title: "Резервная копия настроек")
            QTTCleanCard {
                QTTNavRow(icon: "square.and.arrow.up", title: "Скопировать бэкап (JSON)") {
                    if let json = QTTPrefs.shared().exportBackupJSON() {
                        UIPasteboard.general.string = json
                        QTTSettingsHost.showToast("Бэкап скопирован в буфер обмена")
                    }
                }
                QTTNavRow(icon: "square.and.arrow.down", title: "Восстановить из JSON") {
                    importText = UIPasteboard.general.string ?? ""
                    showImport = true
                }
                QTTNavRow(icon: "arrow.counterclockwise", title: "Сбросить все настройки qTT") {
                    showResetConfirm = true
                }
            }
        }
        .sheet(isPresented: $showImport) {
            NavigationStack {
                VStack(spacing: 12) {
                    TextEditor(text: $importText)
                        .font(.system(.caption, design: .monospaced))
                        .padding(8)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.3)))
                        .padding()
                    Button("Применить бэкап") {
                        let ok = QTTPrefs.shared().importBackupJSON(importText)
                        QTTSettingsHost.showToast(ok ? "Настройки восстановлены!" : "Ошибка формата JSON")
                        if ok { showImport = false }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(store.accentColor)
                    .padding(.bottom, 20)
                }
                .navigationTitle("Импорт JSON")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Закрыть") { showImport = false }
                    }
                }
            }
        }
        .alert("Сбросить настройки?", isPresented: $showResetConfirm) {
            Button("Отмена", role: .cancel) {}
            Button("Сбросить", role: .destructive) {
                QTTPrefs.shared().resetAll()
                QTTSettingsHost.showToast("Все настройки сброшены")
            }
        }
    }
}

struct MemoryDiagPage: View {
    @State private var reportText = QTTDiagnostics.shared().hookHealthReport()
    @State private var showLogs = false

    var body: some View {
        let ram = String(format: "%.1f МБ", QTTDiagnostics.shared().residentMemoryMB())

        QTTSubPageShell(title: "Память и диагностика") {
            QTTCleanCard {
                QTTNavRow(icon: "memorychip", title: "Оперативная память (RSS)", valueBadge: ram) {}
                QTTNavRow(icon: "trash.fill", title: "Очистить кэш (URLCache + tmp)") {
                    let msg = QTTDiagnostics.shared().clearCaches()
                    QTTSettingsHost.showToast(msg)
                }
                QTTNavRow(icon: "doc.text.magnifyingglass", title: "Дамп AWE*-классов (скопировать)") {
                    let dump = QTTDiagnostics.shared().dumpRuntimeClasses()
                    UIPasteboard.general.string = dump
                    reportText = dump
                    QTTSettingsHost.showToast("Дамп скопирован (\(dump.count) симв.)")
                }
                QTTNavRow(icon: "list.bullet.rectangle", title: "Журнал событий мода") {
                    showLogs.toggle()
                }
            }

            QTTSectionHeader(title: "Статус хуков в текущем TikTok IPA")
            QTTCleanCard {
                ScrollView(.horizontal, showsIndicators: true) {
                    Text(reportText)
                        .font(.system(size: 11.5, design: .monospaced))
                        .padding(14)
                        .textSelection(.enabled)
                }
            }

            if showLogs {
                QTTSectionHeader(title: "Журнал событий")
                QTTCleanCard {
                    VStack(alignment: .leading, spacing: 4) {
                        let logs = QTTDiagnostics.shared().recentLogs()
                        if logs.isEmpty {
                            Text("Событий пока нет").font(.caption).foregroundStyle(.secondary)
                        } else {
                            ForEach(logs.suffix(60), id: \.self) { line in
                                Text(line).font(.system(size: 11, design: .monospaced))
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                }
            }
        }
    }
}

struct FaqPage: View {
    var body: some View {
        QTTSubPageShell(title: "Частые вопросы") {
            faqItem(
                q: "Как открыть настройки qTT, если пункт пропал из меню TikTok?",
                a: "Сделайте тап тремя пальцами в любом месте экрана, либо зажмите на 1 секунду вкладку «Профиль» внизу, либо зажмите иконку TikTok на рабочем столе (Quick Action → Настройки мода)."
            )
            faqItem(
                q: "Нужен ли джейлбрейк?",
                a: "Нет. qTT.dylib собран без зависимости от CydiaSubstrate/ElleKit и работает в обычном sideloaded IPA (TrollStore, SideStore, AltStore, ESign, Feather), а также как .deb на джейлбрейке."
            )
            faqItem(
                q: "Если какой-то хук не сработал в новой версии TikTok?",
                a: "Откройте «Дополнительно → Память и диагностика → Дамп AWE*-классов» и отправьте отчёт в наш Telegram-канал — по нему можно мгновенно обновить селекторы."
            )
        }
    }

    private func faqItem(q: String, a: String) -> some View {
        QTTCleanCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(q).font(.system(size: 15, weight: .semibold))
                Text(a).font(.system(size: 13.5)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
        }
    }
}
