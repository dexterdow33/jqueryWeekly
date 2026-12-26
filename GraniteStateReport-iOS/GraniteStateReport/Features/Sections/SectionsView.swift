import SwiftUI

struct SectionsView: View {
    @Environment(SectionStore.self) private var sections

    var body: some View {
        NavigationStack {
            Group {
                if sections.categories.isEmpty {
                    if let message = sections.errorMessage {
                        ContentUnavailableView {
                            Label("Couldn't load sections", systemImage: "wifi.slash")
                        } description: {
                            Text(message)
                        } actions: {
                            Button("Try Again") {
                                Task { await sections.load(force: true) }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    } else {
                        ProgressView()
                    }
                } else {
                    list
                }
            }
            .navigationTitle("Sections")
            .gsrDestinations()
        }
        .task { await sections.load() }
    }

    private var list: some View {
        List {
            if SiteDirectory.series.contains(where: { sections.category(slug: $0.slug) != nil }) {
              Section("Series") {
                ForEach(SiteDirectory.series) { link in
                    if let category = sections.category(slug: link.slug) {
                        NavigationLink(value: Route.category(category)) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(link.title)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Color.gsrInk)
                                Text(link.detail)
                                    .font(.footnote)
                                    .foregroundStyle(Color.gsrMuted)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
              }
            }
            ForEach(sections.topLevel) { category in
                Section {
                    NavigationLink(value: Route.category(category)) {
                        row(category, isParent: true)
                    }
                    ForEach(sections.children(of: category)) { child in
                        NavigationLink(value: Route.category(child)) {
                            row(child, isParent: false)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable { await sections.load(force: true) }
    }

    private func row(_ category: NewsCategory, isParent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(category.name)
                .font(isParent ? .gsrSerif(19, relativeTo: .headline) : .body)
                .foregroundStyle(isParent ? Color.gsrInk : Color.gsrBody)
            if isParent, let summary = category.description {
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(Color.gsrMuted)
                    .lineLimit(3)
            }
        }
        .padding(.vertical, isParent ? 2 : 0)
    }
}

struct CategoryFeedView: View {
    let category: NewsCategory

    @Environment(SectionStore.self) private var sections
    @State private var feed: FeedModel

    init(category: NewsCategory) {
        self.category = category
        _feed = State(initialValue: FeedModel(query: .category(category.id)))
    }

    var body: some View {
        let children = sections.children(of: category)

        ScrollView {
            VStack(spacing: 0) {
                if let summary = category.description {
                    Text(summary)
                        .font(.gsrSerif(15, bold: false, relativeTo: .subheadline))
                        .italic()
                        .foregroundStyle(Color.gsrMuted)
                        .lineSpacing(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    Hairline()
                }
                if !children.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(children) { child in
                                NavigationLink(value: Route.category(child)) {
                                    Text(child.name)
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(Color.gsrSurface, in: Capsule())
                                        .overlay(Capsule().stroke(Color.gsrRule))
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                    }
                    Hairline()
                }
                FeedContent(feed: feed, showsLead: true, emptyTitle: "No stories in this section yet")
            }
        }
        .background(Color.gsrPaper)
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await feed.refresh() }
        .task { await feed.loadIfNeeded() }
    }
}
