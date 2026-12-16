import SwiftUI

struct AppearancePage: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = QTTSettingsStore.shared
    @Binding var path: [QTTDestination]

    var body: some View {
        QTTSubPageShell(title: "Внешний вид") {
            QTTSectionHeader(title: "Оформление настроек")
            QTTCleanCard {
                Picker("Тема", selection: store.intBinding("ui_dark_override", default: 0)) {
                    Text("Системная").tag(0)
                    Text("Тёмная").tag(1)
                    Text("Светлая").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(14)
            }

            QTTSectionHeader(title: "Акцентный цвет приложения")
            QTTCleanCard {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 14) {
                    ForEach(QTTTheme.accentSwatches) { sw in
                        Button {
                            store.accentHex = sw.hex
                        } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    Circle()
                                        .fill(sw.color)
                                        .frame(width: 42, height: 42)
                                    if store.accentHex.uppercased() == sw.hex.uppercased() {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                                Text(sw.name)
                                    .font(.system(size: 11))
                                    .foregroundStyle(QTTTheme.secondaryText(scheme))
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }

            QTTSectionHeader(title: "Стиль оформления")
            QTTCleanCard {
                QTTNavRow(icon: "square.stack.3d.up.fill", title: "Стиль и Стекло") {
                    path.append(.style)
                }
                QTTNavRow(icon: "person.crop.circle.fill", title: "Профиль") {
                    path.append(.profileLook)
                }
                QTTNavRow(icon: "checkmark.seal.fill", title: "Фейк-статистика и галочка") {
                    path.append(.fakeProfile)
                }
                QTTNavRow(icon: "eye.slash", title: "Скрытые элементы интерфейса") {
                    path.append(.hiddenElements)
                }
                QTTNavRow(icon: "sparkles", title: "Прыгающие персонажи (Тето)") {
                    path.append(.mascots)
                }
                QTTNavRow(icon: "rosette", title: "Бейджи и промокоды") {
                    path.append(.badges)
                }
            }
        }
    }
}

struct StylePage: View {
    @ObservedObject private var store = QTTSettingsStore.shared

    var body: some View {
        QTTSubPageShell(title: "Стиль и Стекло") {
            QTTCleanCard {
                QTTToggleRow(icon: "drop.fill", title: "Эффект матового стекла (Glass)", isOn: store.boolBinding("ui_glass_style", default: false))
                QTTToggleRow(icon: "pencil.and.outline", title: "Скетч-стиль (Ink)", isOn: store.boolBinding("ui_sketch_style", default: false))
                QTTToggleRow(icon: "paintbrush.fill", title: "Перекрашивать акцент TikTok", isOn: store.boolBinding("ui_recolor_accent", default: true))
                QTTToggleRow(icon: "textformat", title: "Кастомный шрифт qTT", isOn: store.boolBinding("ui_custom_font", default: false))
            }
        }
    }
}

struct HiddenElementsPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared

    var body: some View {
        QTTSubPageShell(title: "Скрытые элементы") {
            QTTCleanCard {
                QTTToggleRow(icon: "sidebar.right", title: "Скрыть правую панель кнопок", isOn: store.boolBinding("ui_hide_right_bar", default: false))
                QTTToggleRow(icon: "dock.rectangle", title: "Скрыть нижнюю панель вкладок", isOn: store.boolBinding("ui_hide_bottom_bar", default: false))
                QTTToggleRow(icon: "text.below.photo", title: "Скрыть описание и хештеги", isOn: store.boolBinding("ui_hide_captions", default: false))
                QTTToggleRow(icon: "bag.fill", title: "Скрыть вкладку Shop / Магазин", isOn: store.boolBinding("ui_hide_shop", default: true))
                QTTToggleRow(icon: "person.2.fill", title: "Скрыть вкладку Друзья", isOn: store.boolBinding("ui_hide_friends_tab", default: false))
            }
        }
    }
}

struct MascotsPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared

    var body: some View {
        QTTSubPageShell(title: "Прыгающие персонажи") {
            QTTCleanCard {
                QTTToggleRow(
                    icon: "sparkles",
                    title: "Включить персонажей поверх экрана",
                    subtitle: "Тето и багет с прозрачным фоном, не перехватывают нажатия",
                    isOn: store.boolBinding("mascots_enabled", default: false)
                )
                QTTToggleRow(icon: "face.smiling", title: "Тето", isOn: store.boolBinding("mascots_teto", default: true))
                QTTToggleRow(icon: "wand.and.stars", title: "Багет с лицом Тето", isOn: store.boolBinding("mascots_baguette", default: true))
            }

            QTTSectionHeader(title: "Параметры движения")
            QTTCleanCard {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading) {
                        Text("Размер: \(Int(QTTPrefs.shared().double(forKey: "mascots_scale", defaultValue: 1.0) * 100))%")
                            .font(.system(size: 14, weight: .medium))
                        Slider(value: store.doubleBinding("mascots_scale", default: 1.0), in: 0.6...1.6)
                            .tint(store.accentColor)
                    }
                    VStack(alignment: .leading) {
                        Text("Скорость: \(String(format: "%.1fx", QTTPrefs.shared().double(forKey: "mascots_speed", defaultValue: 1.0)))")
                            .font(.system(size: 14, weight: .medium))
                        Slider(value: store.doubleBinding("mascots_speed", default: 1.0), in: 0.4...2.0)
                            .tint(store.accentColor)
                    }
                }
                .padding(16)
            }
        }
        .onChange(of: store.tick) { _ in
            QTTSettingsHost.attachMascotOverlayIfNeeded(to: nil)
        }
    }
}

struct BadgesPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared
    @State private var promo = ""
    @State private var status = ""

    var body: some View {
        QTTSubPageShell(title: "Бейджи") {
            QTTCleanCard {
                QTTToggleRow(
                    icon: "rosette",
                    title: "Отображать бейджи qTT",
                    subtitle: "Загружено из badges.json: \(QTTBadges.shared().loadedCount())",
                    isOn: store.boolBinding("badges_enabled", default: true)
                )
                QTTNavRow(icon: "arrow.clockwise", title: "Обновить badges.json сейчас") {
                    QTTBadges.shared().refreshNow { ok, count in
                        status = ok ? "Обновлено: \(count) бейджей" : "Ошибка загрузки badges.json"
                        QTTSettingsHost.showToast(status)
                    }
                }
            }

            QTTSectionHeader(title: "Активация промокода")
            QTTCleanCard {
                HStack {
                    TextField("Введите промокод", text: $promo)
                        .textFieldStyle(.roundedBorder)
                    Button("Активировать") {
                        if QTTBadges.shared().activatePromoCode(promo) {
                            QTTSettingsHost.showToast("Промокод активирован!")
                            promo = ""
                        } else {
                            QTTSettingsHost.showToast("Некорректный промокод")
                        }
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(store.accentColor)
                }
                .padding(16)
            }
        }
    }
}
