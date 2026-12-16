import SwiftUI

struct RegionPage: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = QTTSettingsStore.shared
    @State private var search = ""

    private var countries: [QTTCountry] {
        let all = QTTPrefs.allCountries()
        if search.trimmingCharacters(in: .whitespaces).isEmpty { return all }
        let q = search.lowercased()
        return all.filter {
            $0.displayName.lowercased().contains(q) ||
            $0.iso.lowercased().contains(q) ||
            $0.carrier.lowercased().contains(q)
        }
    }

    var body: some View {
        let selectedISO = QTTPrefs.shared().regionISO()

        QTTSubPageShell(title: "Регион") {
            QTTCleanCard {
                QTTToggleRow(
                    icon: "globe",
                    title: "Подмена региона",
                    subtitle: "Подменяет SIM, оператора, MCC/MNC и carrier_region без смены языка",
                    isOn: store.boolBinding("region_enabled", default: true)
                )
            }

            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(QTTTheme.secondaryText(scheme))
                TextField("Поиск страны или ISO...", text: $search)
                    .textFieldStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(QTTTheme.cardBackground(scheme))
            )

            QTTSectionHeader(title: "Выберите страну")
            QTTCleanCard {
                ForEach(countries, id: \.iso) { c in
                    Button {
                        QTTPrefs.shared().setString(c.iso, forKey: "region_country")
                        QTTSettingsHost.showToast("Регион: \(c.flag) \(c.displayName)")
                    } label: {
                        HStack(spacing: 14) {
                            Text(c.flag)
                                .font(.system(size: 24))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(c.displayName)
                                    .font(.system(size: 15.5, weight: .medium))
                                    .foregroundStyle(QTTTheme.primaryText(scheme))
                                Text("\(c.iso.uppercased()) · \(c.carrier) (\(c.mccMnc))")
                                    .font(.system(size: 12))
                                    .foregroundStyle(QTTTheme.secondaryText(scheme))
                            }
                            Spacer()
                            if c.iso == selectedISO {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(store.accentColor)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
