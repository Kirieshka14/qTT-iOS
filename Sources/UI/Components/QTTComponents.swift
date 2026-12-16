import SwiftUI

struct QTTCleanCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(QTTTheme.cardBackground(scheme))
        )
    }
}

struct QTTQuickTile: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = QTTSettingsStore.shared
    let icon: String
    let title: String
    let subtitle: String?
    let action: () -> Void

    init(icon: String, title: String, subtitle: String? = nil, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(store.accentColor)
                    Spacer()
                    if let sub = subtitle, !sub.isEmpty {
                        Text(sub)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(QTTTheme.secondaryText(scheme))
                    }
                }
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(QTTTheme.primaryText(scheme))
                    .lineLimit(1)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 94, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(QTTTheme.cardBackground(scheme))
            )
        }
        .buttonStyle(.plain)
    }
}

struct QTTNavRow: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = QTTSettingsStore.shared
    let icon: String
    let title: String
    let valueBadge: String?
    let action: () -> Void

    init(icon: String, title: String, valueBadge: String? = nil, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.valueBadge = valueBadge
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(store.accentColor)
                    .frame(width: 26)
                Text(title)
                    .font(.system(size: 15.5, weight: .medium))
                    .foregroundStyle(QTTTheme.primaryText(scheme))
                    .multilineTextAlignment(.leading)
                Spacer()
                if let val = valueBadge, !val.isEmpty {
                    Text(val)
                        .font(.system(size: 13.5, weight: .regular))
                        .foregroundStyle(QTTTheme.secondaryText(scheme))
                        .lineLimit(1)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(QTTTheme.secondaryText(scheme).opacity(0.65))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct QTTToggleRow: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = QTTSettingsStore.shared
    let icon: String
    let title: String
    let subtitle: String?
    @Binding var isOn: Bool

    init(icon: String, title: String, subtitle: String? = nil, isOn: Binding<Bool>) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self._isOn = isOn
    }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(store.accentColor)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15.5, weight: .medium))
                    .foregroundStyle(QTTTheme.primaryText(scheme))
                if let sub = subtitle, !sub.isEmpty {
                    Text(sub)
                        .font(.system(size: 12.5))
                        .foregroundStyle(QTTTheme.secondaryText(scheme))
                }
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(store.accentColor)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }
}

struct QTTSectionHeader: View {
    @Environment(\.colorScheme) private var scheme
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(QTTTheme.secondaryText(scheme))
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 6)
    }
}

struct QTTSubPageShell<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 10) {
                content
            }
            .padding(.horizontal, 10)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        .background(QTTTheme.pageBackground(scheme).ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
    }
}
