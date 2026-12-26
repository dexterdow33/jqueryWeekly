import SwiftUI

/// One of the site's link groups (Send, Tools, Take Part, Editor) as a native list.
/// Site pages open in the in-app browser; mail, phone and Signal links leave the app.
struct HubView: View {
    let hub: Hub

    @Environment(\.openURL) private var openURL
    @State private var browserPage: BrowserPage?

    var body: some View {
        List {
            Section {
                ForEach(hub.links) { link in
                    Button {
                        open(link)
                    } label: {
                        SiteLinkRow(link: link)
                    }
                }
            } header: {
                Text(hub.intro)
                    .font(.subheadline)
                    .foregroundStyle(Color.gsrMuted)
                    .textCase(nil)
                    .padding(.bottom, 6)
            } footer: {
                if let footnote = hub.footnote {
                    Text(footnote)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(hub.title)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $browserPage) { page in
            SafariView(url: page.url)
                .ignoresSafeArea()
        }
    }

    private func open(_ link: SiteLink) {
        if link.opensOutside {
            openURL(link.url)
            return
        }
        switch LinkTarget.resolve(link.url) {
        case .external(let url):
            openURL(url)
        case .story, .inApp:
            browserPage = BrowserPage(url: link.url)
        }
    }
}

/// Icon, title and the site's one-line description.
struct SiteLinkRow: View {
    let link: SiteLink

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: link.icon)
                .font(.body)
                .foregroundStyle(Color.gsrBrick)
                .frame(width: 26, alignment: .center)
                .padding(.top, 2)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(link.title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.gsrInk)
                if !link.detail.isEmpty {
                    Text(link.detail)
                        .font(.footnote)
                        .foregroundStyle(Color.gsrMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
