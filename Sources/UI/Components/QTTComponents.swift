import SwiftUI

/// Exact 24pt rounded card with zero internal dividers (YouTTheme.cleanCard).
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

/// Exact 2x2 Quick Tile (YouTSettingsHome.buildQuickTile):
/// 96pt minHeight, 24pt radius, 16pt padding, 24pt icon in primaryText top-left, 16.5pt bold title bottom-left.
struct QTTQuickTile: View {
    @Environment(\.colorScheme) private var scheme
    let icon: String
    let title: String
    let flagEmoji: String?
    let action: () -> Void

    init(icon: String, title: String, flagEmoji: String? = nil, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.flagEmoji = flagEmoji
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                if let flag = flagEmoji {
                    Text(flag)
                        .font(.system(size: 24))
                        .frame(width: 26, height: 26)
                        .clipShape(Circle())
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(QTTTheme.primaryText(scheme))
                        .frame(width: 24, height: 24, alignment: .leading)
                }

                Text(title)
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundStyle(QTTTheme.primaryText(scheme))
                    .lineLimit(1)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(QTTTheme.cardBackground(scheme))
            )
        }
        .buttonStyle(.plain)
    }
}

/// Exact YouTSettingsHome.buildTtuNavRow:
/// minHeight 52pt, padding (18, 12, 16, 12), 22pt icon in iconMuted, 16pt bold title, optional valueBadge, muted chevron.
struct QTTNavRow: View {
    @Environment(\.colorScheme) private var scheme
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
            HStack(spacing: 0) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(QTTTheme.iconMuted(scheme))
                    .frame(width: 22, height: 22)
                    .padding(.trailing, 16)

                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(QTTTheme.primaryText(scheme))
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 8)

                if let val = valueBadge, !val.isEmpty {
                    Text(val)
                        .font(.system(size: 14.5, weight: .regular))
                        .foregroundStyle(QTTTheme.secondaryText(scheme))
                        .lineLimit(1)
                        .padding(.trailing, 8)
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(QTTTheme.iconMuted(scheme))
            }
            .padding(.leading, 18)
            .padding(.trailing, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Exact YouTSettingsHome.buildTtuCheckRow with YouTTheme.CheckCircle (NOT generic iOS Toggle!):
/// 22pt iconMuted icon, 16pt bold title, crisp 24x24 CheckCircle on right.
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
        Button {
            withAnimation(.easeInOut(duration: 0.16)) {
                isOn.toggle()
            }
        } label: {
            HStack(spacing: 0) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(QTTTheme.iconMuted(scheme))
                    .frame(width: 22, height: 22)
                    .padding(.trailing, 16)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(QTTTheme.primaryText(scheme))
                        .multilineTextAlignment(.leading)
                    if let sub = subtitle, !sub.isEmpty {
                        Text(sub)
                            .font(.system(size: 12.5, weight: .regular))
                            .foregroundStyle(QTTTheme.secondaryText(scheme))
                            .multilineTextAlignment(.leading)
                    }
                }

                Spacer(minLength: 12)

                ZStack {
                    if isOn {
                        Circle()
                            .fill(store.accentColor)
                            .frame(width: 24, height: 24)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.white)
                    } else {
                        Circle()
                            .stroke(QTTTheme.switchOff(scheme), lineWidth: 2)
                            .frame(width: 24, height: 24)
                    }
                }
            }
            .padding(.leading, 18)
            .padding(.trailing, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
        .padding(.top, 16)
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
            .padding(.horizontal, 8)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        .background(QTTTheme.pageBackground(scheme).ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
    }
}
