import SwiftUI

struct FeedPage: View {
    @ObservedObject private var store = QTTSettingsStore.shared
    @State private var blacklistInput = ""

    var body: some View {
        QTTSubPageShell(title: "Лента и плеер") {
            QTTSectionHeader(title: "Фильтрация ленты")
            QTTCleanCard {
                QTTToggleRow(icon: "nosign", title: "Убрать рекламу", isOn: store.boolBinding("feed_hide_ads", default: true))
                QTTToggleRow(icon: "photo", title: "Убрать фотографии", isOn: store.boolBinding("feed_hide_photos", default: false))
                QTTToggleRow(icon: "circle.dashed", title: "Убрать истории", isOn: store.boolBinding("feed_hide_stories", default: false))
                QTTToggleRow(icon: "play.rectangle", title: "Убрать видео", isOn: store.boolBinding("feed_hide_videos", default: false))
                QTTToggleRow(icon: "dot.radiowaves.left.and.right", title: "Убрать прямые эфиры (LIVE)", isOn: store.boolBinding("feed_hide_live", default: false))
                QTTToggleRow(icon: "dice.fill", title: "Пропуск казино / ставок (CasinoSkip)", isOn: store.boolBinding("feed_casino_skip", default: false))
                QTTToggleRow(icon: "rectangle.compress.vertical", title: "Упрощённая лента (SimpleFeed)", isOn: store.boolBinding("feed_simple", default: false))
            }

            QTTSectionHeader(title: "Загрузки без водяных знаков")
            QTTCleanCard {
                QTTToggleRow(icon: "arrow.down.to.line", title: "Видео без водяного знака", isOn: store.boolBinding("dl_no_watermark", default: true))
                QTTToggleRow(icon: "photo.on.rectangle", title: "Фото без водяного знака", isOn: store.boolBinding("dl_photo_no_watermark", default: true))
                QTTToggleRow(icon: "person.crop.circle.badge.checkmark", title: "Сохранение аватарок", isOn: store.boolBinding("dl_avatar", default: true))
                QTTToggleRow(icon: "bubble.left.and.bubble.right", title: "Картинки из комментариев", isOn: store.boolBinding("dl_comment_img", default: true))
                QTTToggleRow(icon: "link.badge.plus", title: "Очистка ссылок (убрать трекеры)", isOn: store.boolBinding("dl_clean_links", default: true))
            }

            QTTSectionHeader(title: "Плеер и воспроизведение")
            QTTCleanCard {
                QTTToggleRow(icon: "slider.horizontal.below.rectangle", title: "Полоса перемотки на всех видео", isOn: store.boolBinding("player_seekbar", default: true))
                QTTToggleRow(icon: "waveform.path", title: "Волнообразная полоса (WavySeek)", isOn: store.boolBinding("player_wavy_seek", default: false))
                QTTToggleRow(icon: "speaker.wave.3.fill", title: "Разблокировать отключённый звук", isOn: store.boolBinding("player_unlock_sound", default: true))
                QTTToggleRow(icon: "play.square.stack", title: "Фоновое воспроизведение", isOn: store.boolBinding("player_background_play", default: true))
                QTTToggleRow(icon: "arrow.down.forward.and.arrow.up.backward", title: "Автоскролл ленты", isOn: store.boolBinding("feed_auto_scroll", default: false))
                QTTToggleRow(icon: "fast.forward.fill", title: "Жесты скорости (2x / 3x)", isOn: store.boolBinding("feed_speed_gesture", default: true))
                QTTToggleRow(icon: "clock.arrow.circlepath", title: "Возобновлять с места паузы", isOn: store.boolBinding("feed_playback_resume", default: false))
                QTTToggleRow(icon: "calendar", title: "Показывать дату публикации", isOn: store.boolBinding("feed_dates", default: true))
                QTTToggleRow(icon: "forward.end.alt.fill", title: "SponsorBlock (пропуск интеграций)", isOn: store.boolBinding("feed_sponsorblock", default: false))
                QTTToggleRow(icon: "tray.full.fill", title: "Лимит «Видео офлайн» → 1 000 000", isOn: store.boolBinding("feed_offline_limit", default: true))
            }

            QTTSectionHeader(title: "Комментарии")
            QTTCleanCard {
                QTTToggleRow(icon: "text.alignleft", title: "Длинные комментарии", isOn: store.boolBinding("comments_long", default: true))
                QTTToggleRow(icon: "doc.on.doc", title: "Копирование текста комментариев", isOn: store.boolBinding("comments_copy", default: true))
                QTTToggleRow(icon: "link", title: "Кликабельные ссылки в комментариях", isOn: store.boolBinding("comments_links", default: true))
            }

            QTTSectionHeader(title: "Чёрный список слов / тегов")
            QTTCleanCard {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        TextField("Слово или #хештег", text: $blacklistInput)
                            .textFieldStyle(.roundedBorder)
                        Button("Добавить") {
                            let word = blacklistInput.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !word.isEmpty else { return }
                            var arr = QTTPrefs.shared().stringArray(forKey: "feed_blacklist")
                            if !arr.contains(word) {
                                arr.append(word)
                                QTTPrefs.shared().setStringArray(arr, forKey: "feed_blacklist")
                            }
                            blacklistInput = ""
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(store.accentColor)
                    }
                    let list = QTTPrefs.shared().stringArray(forKey: "feed_blacklist")
                    if !list.isEmpty {
                        ForEach(list, id: \.self) { item in
                            HStack {
                                Text(item).font(.system(size: 14))
                                Spacer()
                                Button {
                                    var arr = QTTPrefs.shared().stringArray(forKey: "feed_blacklist")
                                    arr.removeAll { $0 == item }
                                    QTTPrefs.shared().setStringArray(arr, forKey: "feed_blacklist")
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
