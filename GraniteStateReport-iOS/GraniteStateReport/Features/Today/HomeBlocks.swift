import SwiftUI

// The blocks of the front page, in the order the site stacks them.

/// The site's shortcut bar: round buttons for Send, Tools, Take Part, Board and Editor.
struct ShortcutBar: View {
    /// Opens a site page in the in-app browser.
    let open: (URL) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach([Hub.send, .tools, .takePart], id: \.self) { hub in
                NavigationLink(value: Route.hub(hub)) {
                    ShortcutLabel(icon: hub.icon, title: hub.shortTitle)
                }
                .buttonStyle(.plain)
            }
            Button {
                open(SiteDirectory.board.url)
            } label: {
                ShortcutLabel(icon: SiteDirectory.board.icon, title: "Board")
            }
            .buttonStyle(.plain)
            NavigationLink(value: Route.hub(.editor)) {
                ShortcutLabel(icon: Hub.editor.icon, title: Hub.editor.shortTitle)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
    }
}

private struct ShortcutLabel: View {
    let icon: String
    let title: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Color.gsrInk)
                .frame(width: 44, height: 44)
                .background(Color.gsrSurface, in: Circle())
                .overlay(Circle().stroke(Color.gsrRule, lineWidth: 1))
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .tracking(0.6)
                .foregroundStyle(Color.gsrInk)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
    }
}

/// The navy "Your Voice" panel: the newest open poll and a way to vote on the site.
struct VoiceCard: View {
    let poll: VoicePoll
    let moreOpen: Int
    let open: (URL) -> Void

    private var moreLabel: String {
        moreOpen == 1 ? "1 more open poll" : "\(moreOpen) more open polls"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                Label("YOUR VOICE", systemImage: "megaphone.fill")
                    .font(.caption2.weight(.heavy))
                    .tracking(1.2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(red: 0.69, green: 0.29, blue: 0.22), in: Capsule())
                Spacer(minLength: 8)
                Button {
                    open(poll.url)
                } label: {
                    HStack(spacing: 6) {
                        Text("Vote")
                        Image(systemName: "arrow.right")
                            .accessibilityHidden(true)
                    }
                    .font(.subheadline.weight(.bold))
                    .lineLimit(1)
                    .fixedSize()
                    .foregroundStyle(Color(red: 0.10, green: 0.18, blue: 0.29))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Color.white, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Vote on the site")
            }
            Text("Verified N.H. residents are answering")
                .font(.caption)
                .foregroundStyle(Color.white.opacity(0.8))
            Text(poll.question)
                .font(.gsrSerif(18, relativeTo: .headline))
                .foregroundStyle(Color.white)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                if let status = poll.status {
                    Text(status)
                }
                if moreOpen > 0 {
                    Button {
                        open(SiteDirectory.voice.url)
                    } label: {
                        Text(verbatim: moreLabel)
                            .underline()
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .font(.caption)
            .foregroundStyle(Color.white.opacity(0.8))
            .padding(.vertical, -6)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gsrNavy, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

/// The four tools the site features, two to a row.
struct ToolTiles: View {
    let open: (URL) -> Void

    private let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(SiteDirectory.featuredTools) { tool in
                Button {
                    open(tool.url)
                } label: {
                    VStack(spacing: 6) {
                        Text(tool.title)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Color.gsrInk)
                            .multilineTextAlignment(.center)
                        HStack(spacing: 4) {
                            Text(tool.detail.uppercased())
                            Image(systemName: "arrow.right")
                                .accessibilityHidden(true)
                        }
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .foregroundStyle(Color.gsrBrick)
                    }
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 8)
                    .background(Color.gsrTile)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(Color.gsrBrick)
                            .frame(height: 3)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// A titled list of sections or series. Known sections open natively; the rest open on the site.
struct SectionDirectory: View {
    let title: String
    let links: [SectionLink]
    let open: (URL) -> Void

    @Environment(SectionStore.self) private var sections

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(text: title)
                .padding(.bottom, 4)
            ForEach(links) { link in
                if let category = sections.category(slug: link.slug) {
                    NavigationLink(value: Route.category(category)) {
                        DirectoryRow(title: link.title, detail: link.detail)
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        open(link.url)
                    } label: {
                        DirectoryRow(title: link.title, detail: link.detail)
                    }
                    .buttonStyle(.plain)
                }
                Hairline()
            }
        }
    }
}

/// A titled list of site pages.
struct LinkDirectory: View {
    let title: String
    let links: [SiteLink]
    let open: (URL) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(text: title)
                .padding(.bottom, 4)
            ForEach(links) { link in
                Button {
                    open(link.url)
                } label: {
                    DirectoryRow(title: link.title, detail: link.detail)
                }
                .buttonStyle(.plain)
                Hairline()
            }
        }
    }
}

struct DirectoryRow: View {
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.gsrInk)
                if !detail.isEmpty {
                    Text(detail)
                        .font(.gsrSerif(15, bold: false, relativeTo: .subheadline))
                        .foregroundStyle(Color.gsrMuted)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.gsrRule)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// The email sign-up block and the tip line that closes the front page.
struct HomeFooter: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(text: "Get the next report by email")
            Text("Free. One email when a report publishes. Unsubscribe whenever you want. The same email opens the subscriber-only tool pages.")
                .font(.gsrSerif(15, bold: false, relativeTo: .subheadline))
                .foregroundStyle(Color.gsrBody)
                .lineSpacing(2)
                .padding(.top, 12)
            Button {
                openURL(GSR.page("subscribe"))
            } label: {
                HStack(spacing: 6) {
                    Text("Subscribe")
                    Image(systemName: "arrow.up.right")
                        .accessibilityHidden(true)
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .background(Color.gsrNavy)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .accessibilityHint("Opens the sign-up page in Safari")

            Hairline()
                .padding(.top, 22)
            Text("Send tips. A stonewalled records request, an official counting on nobody checking:")
                .font(.gsrSerif(15, bold: false, relativeTo: .subheadline))
                .foregroundStyle(Color.gsrBody)
                .lineSpacing(2)
                .padding(.top, 16)
            VStack(alignment: .leading, spacing: 0) {
                Button(GSR.email) { openURL(GSR.emailURL) }
                    .frame(minHeight: 40)
                Button(GSR.phoneDisplay) { openURL(GSR.phoneURL) }
                    .frame(minHeight: 40)
            }
            .font(.footnote.weight(.semibold))
            .tint(Color.gsrBrick)
            .padding(.top, 8)
            Text("\(GSR.name) \u{00B7} Franklin, New Hampshire")
                .font(.caption)
                .foregroundStyle(Color.gsrMuted)
                .padding(.top, 14)
        }
    }
}

/// Every report, newest first, with no end.
struct AllReportsView: View {
    @State private var feed = FeedModel(query: .latest)

    var body: some View {
        ScrollView {
            FeedContent(feed: feed)
        }
        .background(Color.gsrPaper)
        .navigationTitle("All Reports")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await feed.refresh() }
        .task { await feed.loadIfNeeded() }
    }
}
