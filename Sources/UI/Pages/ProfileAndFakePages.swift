import SwiftUI

struct ProfileLookPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared

    var body: some View {
        QTTSubPageShell(title: "Профиль") {
            QTTSectionHeader(title: "Ник")
            QTTCleanCard {
                VStack(spacing: 12) {
                    TextField("Имя в qTT (пусто — как в TikTok)", text: store.stringBinding("profile_custom_nick", default: ""))
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 6)

                QTTToggleRow(icon: "rainbow", title: "Разноцветный ник", isOn: store.boolBinding("profile_rainbow_nick", default: false))
                QTTToggleRow(icon: "bold", title: "Полужирный ник", isOn: store.boolBinding("profile_bold_nick", default: false))
                QTTToggleRow(icon: "sun.max.fill", title: "Мягкое свечение ника", isOn: store.boolBinding("profile_glow_nick", default: false))
            }

            QTTSectionHeader(title: "Страница профиля")
            QTTCleanCard {
                Picker("Форма аватарок", selection: store.intBinding("ui_avatar_shape", default: 0)) {
                    Text("Круг").tag(0)
                    Text("Сквиркл").tag(1)
                    Text("Квадрат").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(14)

                QTTNavRow(icon: "arrow.counterclockwise", title: "Сбросить оформление профиля") {
                    QTTPrefs.shared().setString("", forKey: "profile_custom_nick")
                    QTTPrefs.shared().setBool(false, forKey: "profile_rainbow_nick")
                    QTTPrefs.shared().setBool(false, forKey: "profile_bold_nick")
                    QTTPrefs.shared().setBool(false, forKey: "profile_glow_nick")
                    QTTPrefs.shared().setInteger(0, forKey: "ui_avatar_shape")
                    QTTSettingsHost.showToast("Оформление профиля сброшено")
                }
            }
        }
    }
}

struct FakeProfilePage: View {
    @ObservedObject private var store = QTTSettingsStore.shared

    var body: some View {
        QTTSubPageShell(title: "Фейк-статистика") {
            QTTSectionHeader(title: "Верификация")
            QTTCleanCard {
                QTTToggleRow(icon: "checkmark.seal.fill", title: "Фейк галочка верификации", isOn: store.boolBinding("fake_verify", default: false))
            }

            QTTSectionHeader(title: "Подписчики")
            QTTCleanCard {
                QTTToggleRow(icon: "person.2.fill", title: "Фейк подписчики", isOn: store.boolBinding("fake_followers_on", default: false))
                HStack {
                    Text("Количество")
                    Spacer()
                    TextField("1000000", text: store.stringBinding("fake_followers_count", default: "1000000"))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 140)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
            }

            QTTSectionHeader(title: "Подписки")
            QTTCleanCard {
                QTTToggleRow(icon: "person.badge.plus", title: "Фейк подписки", isOn: store.boolBinding("fake_following_on", default: false))
                HStack {
                    Text("Количество")
                    Spacer()
                    TextField("42", text: store.stringBinding("fake_following_count", default: "42"))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 140)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
            }

            QTTSectionHeader(title: "Лайки в профиле")
            QTTCleanCard {
                QTTToggleRow(icon: "heart.fill", title: "Фейк лайки в профиле", isOn: store.boolBinding("fake_likes_on", default: false))
                HStack {
                    Text("Всего лайков")
                    Spacer()
                    TextField("5000000", text: store.stringBinding("fake_likes_count", default: "5000000"))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 140)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
            }

            QTTSectionHeader(title: "Просмотры своих видео")
            QTTCleanCard {
                QTTToggleRow(icon: "play.fill", title: "Фейк просмотры", isOn: store.boolBinding("fake_views_on", default: false))
                HStack {
                    Text("От")
                    TextField("10000", text: store.stringBinding("fake_views_min", default: "10000"))
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    Text("до")
                    TextField("500000", text: store.stringBinding("fake_views_max", default: "500000"))
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
            }
        }
    }
}
