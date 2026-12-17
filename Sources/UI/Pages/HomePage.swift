import SwiftUI

enum QTTDestination: Hashable {
    case region
    case feed
    case appearance
    case profileLook
    case fakeProfile
    case hiddenElements
    case style
    case badges
    case mascots
    case streaks
    case ghost
    case recalled
    case extra
    case memory
    case faq
}

struct QTTSettingsRootView: View {
    @Environment(\.colorScheme) private var systemScheme
    @ObservedObject private var store = QTTSettingsStore.shared
    @State private var path: [QTTDestination] = []
    @State private var updateMessage: String?
    @State private var showUpdateAlert = false
    @State private var showOverflowMenu = false
    @State private var showTermsAlert = false
    let onClose: () -> Void

    private var activeScheme: ColorScheme {
        store.preferredColorScheme ?? systemScheme
    }

    private var heroInk: Color {
        activeScheme == .dark ? Color(qttHex: "#FFEDF4") : Color(qttHex: "#542238")
    }

    var body: some View {
        ZStack {
            NavigationStack(path: $path) {
                homeBody
                    .navigationDestination(for: QTTDestination.self) { dest in
                        switch dest {
                        case .region: RegionPage()
                        case .feed: FeedPage()
                        case .appearance: AppearancePage(path: $path)
                        case .profileLook: ProfileLookPage()
                        case .fakeProfile: FakeProfilePage()
                        case .hiddenElements: HiddenElementsPage()
                        case .style: StylePage()
                        case .badges: BadgesPage()
                        case .mascots: MascotsPage()
                        case .streaks: StreaksPage()
                        case .ghost: GhostPage()
                        case .recalled: RecalledPage()
                        case .extra: ExtraPage(path: $path)
                        case .memory: MemoryDiagPage()
                        case .faq: FaqPage()
                        }
                    }
            }
            .tint(store.accentColor)
            .preferredColorScheme(store.preferredColorScheme)

            if QTTPrefs.shared().bool(forKey: "mascots_enabled", defaultValue: false) {
                JumpingMascotOverlayView()
            }
        }
        .alert("Обновление qTT", isPresented: $showUpdateAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(updateMessage ?? "")
        }
        .alert("Условия использования", isPresented: $showTermsAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("qTT — независимая модификация TikTok. Используйте мод на свой страх и риск. Официальный канал: t.me/velarte1")
        }
    }

    private var homeBody: some View {
        let country = QTTPrefs.shared().currentCountry()

        return ZStack(alignment: .top) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    LavaHeaderView(onCheckUpdates: checkUpdates)

                    VStack(spacing: 10) {
                        // Drag pill handle (44x4 exact)
                        Capsule()
                            .fill(QTTTheme.dragPill(activeScheme))
                            .frame(width: 44, height: 4)
                            .padding(.top, 10)
                            .padding(.bottom, 4)

                        // 2x2 Quick Tiles (exact 8dp gap, 24dp radius, icon top-left, title ONLY bottom-left!)
                        VStack(spacing: 8) {
                            HStack(spacing: 8) {
                                QTTQuickTile(
                                    icon: "globe",
                                    title: "Регион",
                                    flagEmoji: country.flag
                                ) { path.append(.region) }

                                QTTQuickTile(
                                    icon: "play.circle",
                                    title: "Лента"
                                ) { path.append(.feed) }
                            }

                            HStack(spacing: 8) {
                                QTTQuickTile(
                                    icon: "paintpalette",
                                    title: "Внешний вид"
                                ) { path.append(.appearance) }

                                QTTQuickTile(
                                    icon: "forward.end",
                                    title: "Автопродление"
                                ) { path.append(.streaks) }
                            }
                        }

                        // Card 1: Режим призрака + Удаленные сообщения
                        QTTCleanCard {
                            QTTNavRow(icon: "eye.slash", title: "Режим призрака") {
                                path.append(.ghost)
                            }
                            QTTNavRow(icon: "trash", title: "Удаленные сообщения") {
                                path.append(.recalled)
                            }
                        }

                        // Card 2: Дополнительно
                        QTTCleanCard {
                            QTTNavRow(icon: "gearshape", title: "Дополнительно") {
                                path.append(.extra)
                            }
                        }

                        // Section: Сообщество
                        QTTSectionHeader(title: "Сообщество")
                        QTTCleanCard {
                            QTTNavRow(icon: "paperplane", title: "Мы в Telegram") {
                                if let url = URL(string: QTTTelegramURL) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            QTTNavRow(icon: "questionmark.circle", title: "Частые вопросы") {
                                path.append(.faq)
                            }
                        }

                        // Section: Прочее
                        QTTSectionHeader(title: "Прочее")
                        QTTCleanCard {
                            QTTToggleRow(
                                icon: "arrow.down.circle",
                                title: "Автоматические обновления",
                                isOn: store.boolBinding("auto_updates", default: true)
                            )
                            QTTToggleRow(
                                icon: "chart.bar",
                                title: "Делиться анонимной статистикой",
                                isOn: store.boolBinding("anon_stats", default: false)
                            )
                        }

                        // Footer (exact match to YouTSettingsHome.java:625-638)
                        VStack(spacing: 2) {
                            Text("Используя qTT, вы соглашаетесь с нашими")
                                .font(.system(size: 12.5))
                                .foregroundStyle(QTTTheme.secondaryText(activeScheme))
                            Button {
                                showTermsAlert = true
                            } label: {
                                Text("Условиями использования")
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundStyle(QTTTheme.primaryText(activeScheme))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 16)
                        .padding(.bottom, 10)
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 36)
                    .background(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(QTTTheme.pageBackground(activeScheme))
                    )
                    .offset(y: -28)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(QTTTheme.pageBackground(activeScheme).ignoresSafeArea())

            // Sticky Top Bar (exact 38x38 translucent circles: ← left, ⋮ right)
            HStack {
                Button(action: onClose) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(heroInk)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Color.white.opacity(0.20)))
                }
                .buttonStyle(.plain)

                Spacer()

                Menu {
                    Button {
                        path.append(.memory)
                    } label: {
                        Label("Диагностика (AWE Dump)", systemImage: "cpu")
                    }
                    Button(role: .destructive) {
                        QTTPrefs.shared().resetAll()
                        QTTSettingsHost.showToast("Настройки qTT сброшены")
                    } label: {
                        Label("Сбросить настройки", systemImage: "arrow.counterclockwise")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .rotationEffect(.degrees(90))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(heroInk)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Color.white.opacity(0.20)))
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func checkUpdates() {
        guard let url = URL(string: QTTUpdateURL) else { return }
        URLSession.shared.dataTask(with: url) { data, _, err in
            DispatchQueue.main.async {
                if let err = err {
                    updateMessage = "Не удалось проверить обновления: \(err.localizedDescription)"
                    showUpdateAlert = true
                    return
                }
                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let remote = json["version"] as? String else {
                    updateMessage = "У вас установлена актуальная версия qTT v\(QTTVersionString)."
                    showUpdateAlert = true
                    return
                }
                if remote == QTTVersionString {
                    updateMessage = "У вас установлена последняя версия qTT v\(QTTVersionString)."
                } else {
                    let notes = (json["notes"] as? String) ?? ""
                    updateMessage = "Доступна версия qTT v\(remote).\n\(notes)\n\nОбновите через AltStore/SideStore/ESign или GitHub Releases."
                }
                showUpdateAlert = true
            }
        }.resume()
    }
}
