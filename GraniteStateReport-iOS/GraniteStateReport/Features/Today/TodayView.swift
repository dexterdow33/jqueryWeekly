import SwiftUI

struct TodayView: View {
    @Environment(Router.self) private var router
    @Environment(\.openURL) private var openURL

    @State private var feed = FeedModel(query: .latest, cacheName: "front-page")
    @State private var path: [Route] = []
    @State private var live: LiveStatus?
    @State private var polls: [VoicePoll] = []
    @State private var browserPage: BrowserPage?
    @State private var showsAbout = false

    /// Stories on the front page before "All reports", as on the site.
    private let frontPageCount = 8

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 0) {
                    dateline
                    if let live, live.live {
                        liveBanner(live)
                    }
                    ShortcutBar(open: { openPage($0) })
                    Hairline()
                    if let poll = polls.first {
                        VoiceCard(poll: poll, moreOpen: polls.count - 1, open: { openPage($0) })
                            .padding(.horizontal, 16)
                            .padding(.top, 14)
                    }
                    SectionHeader(text: "Latest reports")
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        .padding(.bottom, 12)
                    FeedContent(feed: feed, showsLead: true, limit: frontPageCount)
                    if !feed.articles.isEmpty {
                        directory
                    }
                }
            }
            .background(Color.gsrPaper)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Image("Masthead")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 26)
                        .accessibilityLabel(GSR.name)
                        .accessibilityAddTraits(.isHeader)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showsAbout = true
                    } label: {
                        Image(systemName: "info.circle")
                    }
                    .accessibilityLabel("About and settings")
                }
            }
            .refreshable {
                await feed.refresh()
                await loadExtras()
            }
            .gsrDestinations()
            .fullScreenCover(item: $browserPage) { page in
                SafariView(url: page.url)
                    .ignoresSafeArea()
            }
        }
        .task {
            await feed.loadIfNeeded()
            await loadExtras()
        }
        .onChange(of: router.pendingPostID, initial: true) { _, postID in
            guard let postID else { return }
            showsAbout = false
            browserPage = nil
            path = [.post(id: postID)]
            router.pendingPostID = nil
        }
        .sheet(isPresented: $showsAbout) {
            AboutView()
        }
    }

    private var dateline: some View {
        VStack(spacing: 4) {
            Text(Date().formatted(date: .complete, time: .omitted).uppercased())
                .font(.caption2.weight(.semibold))
                .tracking(1.2)
                .foregroundStyle(Color.gsrMuted)
            Text("\(GSR.tagline) \u{00B7} \(GSR.location)".uppercased())
                .font(.caption2.weight(.bold))
                .tracking(1.2)
                .foregroundStyle(Color.gsrBrick)
                .multilineTextAlignment(.center)
            Text(GSR.standfirst)
                .font(.gsrSerif(14, bold: false, relativeTo: .footnote))
                .italic()
                .foregroundStyle(Color.gsrMuted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Hairline() }
    }

    /// Everything under the latest reports: the full feed, tools, sections, series and sign-up.
    private var directory: some View {
        VStack(alignment: .leading, spacing: 28) {
            NavigationLink(value: Route.allReports) {
                HStack(spacing: 8) {
                    Text("All reports in the newsroom")
                    Image(systemName: "arrow.right")
                        .accessibilityHidden(true)
                }
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(Color.gsrNavy)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(text: "Tools")
                ToolTiles(open: { openPage($0) })
            }
            SectionDirectory(title: "Sections", links: SiteDirectory.sections, open: { openPage($0) })
            SectionDirectory(title: "Series", links: SiteDirectory.series, open: { openPage($0) })
            LinkDirectory(title: "Take part", links: Hub.takePart.links, open: { openPage($0) })
            HomeFooter()
        }
        .padding(.horizontal, 16)
        .padding(.top, 22)
        .padding(.bottom, 32)
    }

    /// Site pages open in the in-app browser. Pages that take money or sign-ups go to Safari.
    private func openPage(_ url: URL) {
        switch LinkTarget.resolve(url) {
        case .story(let slug):
            path.append(.slug(slug))
        case .inApp(let page):
            browserPage = BrowserPage(url: page)
        case .external(let outside):
            openURL(outside)
        }
    }

    private func liveBanner(_ status: LiveStatus) -> some View {
        Button {
            if let url = status.watchURL {
                openURL(url)
            }
        } label: {
            HStack(spacing: 10) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 8, height: 8)
                VStack(alignment: .leading, spacing: 2) {
                    Text((status.label ?? "GSR is live").uppercased())
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                    if let title = status.title, !title.isEmpty {
                        Text(title)
                            .font(.subheadline)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "play.fill")
            }
            .foregroundStyle(Color.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(red: 0.69, green: 0.29, blue: 0.22))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the live stream")
    }

    /// The live banner and the open polls. Either can fail without touching the stories.
    private func loadExtras() async {
        live = try? await WordPressAPI.shared.liveStatus()
        if let fresh = try? await WordPressAPI.shared.voicePolls() {
            polls = fresh
        }
    }
}
