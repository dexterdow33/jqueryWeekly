import Foundation

/// A destination on the site, with the one-line description the site gives it.
struct SiteLink: Identifiable, Hashable {
    let title: String
    let detail: String
    let url: URL
    var icon: String = "doc.text"
    /// True for links that belong to another app, such as Mail, Phone or Signal.
    var opensOutside = false

    var id: String { title + url.absoluteString }
}

/// A section or series on the front page. Opens natively when the section is known,
/// and on the site when it is not.
struct SectionLink: Identifiable, Hashable {
    let title: String
    let detail: String
    /// The WordPress category slug.
    let slug: String
    /// Where the site keeps it, for the fallback.
    let path: String

    var id: String { slug }
    var url: URL { GSR.link(path) }
}

/// The groups of links the site keeps in its shortcut bar.
enum Hub: String, Hashable, CaseIterable {
    case send, tools, takePart, editor
}

/// The front page's directory. Where the site prints a description, this uses the site's
/// wording, so a change on the site is a one-line edit here.
enum SiteDirectory {

    /// Top-level sections in the order of the site's menu.
    static let sectionOrder = [
        "news-reporting", "watchdog-accountability", "law", "civic-political",
        "artificial-intelligence", "technology-ai", "community-culture", "analysis"
    ]

    static let sections: [SectionLink] = [
        SectionLink(title: "Accountability",
                    detail: "Right to Know, public records, police, public money.",
                    slug: "watchdog-accountability",
                    path: "/category/watchdog-accountability/"),
        SectionLink(title: "Law & Courts",
                    detail: "Courts, constitutional law, press freedom, Jobs in the Law.",
                    slug: "law",
                    path: "/category/law/"),
        SectionLink(title: "Politics",
                    detail: "Election 2026, the Statehouse, bills and votes.",
                    slug: "civic-political",
                    path: "/category/civic-political/"),
        SectionLink(title: "News",
                    detail: "Investigations, explainers, local and national.",
                    slug: "news-reporting",
                    path: "/category/news-reporting/"),
        SectionLink(title: "Community",
                    detail: "Health, the economy, housing, the Lakes Region.",
                    slug: "community-culture",
                    path: "/category/community-culture/"),
        SectionLink(title: "Opinion",
                    detail: "Signed argument and commentary.",
                    slug: "analysis",
                    path: "/category/analysis/")
    ]

    static let series: [SectionLink] = [
        SectionLink(title: "The Power Playbook",
                    detail: "The 48 Laws of Power, tested against the New Hampshire political record.",
                    slug: "the-48-laws-of-power-series",
                    path: "/category/watchdog-accountability/the-48-laws-of-power-series/"),
        SectionLink(title: "Jobs in the Law",
                    detail: "Who does the law\u{2019}s work in New Hampshire, what it pays, where the pressure sits.",
                    slug: "jobs-in-the-law",
                    path: "/category/law/jobs-in-the-law/"),
        SectionLink(title: "The Bill of Rights",
                    detail: "Each amendment, read against the New Hampshire record and the 2032 drafts.",
                    slug: "bill-of-rights-series",
                    path: "/category/law/bill-of-rights-series/"),
        SectionLink(title: "Special Series",
                    detail: "Multi-part reporting, collected.",
                    slug: "special-series-deep-dives",
                    path: "/category/news-reporting/special-series-deep-dives/")
    ]

    /// The four tools the front page features, in its order.
    static let featuredTools: [SiteLink] = [
        SiteLink(title: "The Noncompliance List",
                 detail: "Open the list",
                 url: GSR.link("/noncompliance-list/")),
        SiteLink(title: "91-A Request Builder",
                 detail: "Build a request",
                 url: GSR.link("/91a-request-builder/")),
        SiteLink(title: "Granite State Archive",
                 detail: "Open the archive",
                 url: GSR.link("/archive/")),
        SiteLink(title: "Nothing to See Here",
                 detail: "Drop a document",
                 url: GSR.link("/nothing-to-see-here/"))
    ]

    static let board = SiteLink(
        title: "Community Board",
        detail: "Posted by New Hampshire neighbors. A person reads every listing before it runs.",
        url: GSR.link("/board/"),
        icon: "list.bullet.rectangle"
    )

    static let voice = SiteLink(
        title: "Your Voice",
        detail: "Polls, surveys and petitions for verified New Hampshire residents.",
        url: GSR.link("/voice/"),
        icon: "megaphone"
    )
}

extension Hub {
    /// The label under the shortcut button.
    var shortTitle: String {
        switch self {
        case .send: return "Send"
        case .tools: return "Tools"
        case .takePart: return "Take Part"
        case .editor: return "Editor"
        }
    }

    var title: String {
        switch self {
        case .send: return "Send GSR Something"
        case .tools: return "GSR Tools"
        case .takePart: return "Take Part"
        case .editor: return "Reach the Editor"
        }
    }

    var icon: String {
        switch self {
        case .send: return "paperplane"
        case .tools: return "wrench.and.screwdriver"
        case .takePart: return "megaphone"
        case .editor: return "envelope"
        }
    }

    var intro: String {
        switch self {
        case .send:
            return "Any file type, up to 2 GB each. Nothing has to be typed."
        case .tools:
            return "Free, built by this newsroom. The 91-A Request Builder and Redact open with a free email subscription."
        case .takePart:
            return "Ways for readers to join in on the site."
        case .editor:
            return "For anything sensitive, use Signal or the mail."
        }
    }

    /// Printed under the links.
    var footnote: String? {
        switch self {
        case .send:
            return "Uploads go through the site\u{2019}s own forms. For sensitive material, call \(GSR.phoneDisplay) before you send anything."
        case .editor:
            return "By mail, no return address: \(GSR.mailingAddress)"
        case .tools, .takePart:
            return nil
        }
    }

    var links: [SiteLink] {
        switch self {
        case .send:
            return [
                SiteLink(title: "A tip or a lead",
                         detail: "A stonewalled request, an official counting on nobody checking.",
                         url: GSR.link("/tips/"),
                         icon: "lightbulb"),
                SiteLink(title: "A government record",
                         detail: "The memo, the email, the contract, the complaint log.",
                         url: GSR.link("/archive/#gsrdb-archive"),
                         icon: "doc.text"),
                SiteLink(title: "Data, a study, a report",
                         detail: "Research files for the newsroom.",
                         url: GSR.link("/research-files/"),
                         icon: "chart.bar.doc.horizontal"),
                SiteLink(title: "Your own story",
                         detail: "What happened to you, with whatever proof you have.",
                         url: GSR.link("/share-your-story/"),
                         icon: "text.bubble"),
                SiteLink(title: "From inside an agency",
                         detail: "For people who work in the building.",
                         url: GSR.link("/inside-the-building/"),
                         icon: "building.columns"),
                SiteLink(title: "No names attached",
                         detail: "Leave everything blank and send.",
                         url: GSR.link("/nothing-to-see-here/"),
                         icon: "eye.slash")
            ]
        case .tools:
            return [
                SiteLink(title: "91-A Request Builder",
                         detail: "Writes a Right-to-Know request that cites RSA 91-A:4 and computes the five-business-day response date.",
                         url: GSR.link("/91a-request-builder/"),
                         icon: "square.and.pencil"),
                SiteLink(title: "Redact",
                         detail: "Black out a document so the text underneath is gone, not covered.",
                         url: GSR.link("/2026/09/19/redact/"),
                         icon: "rectangle.fill"),
                SiteLink(title: "The Noncompliance List",
                         detail: "Which public bodies meet their RSA 91-A duties, and which do not.",
                         url: GSR.link("/noncompliance-list/"),
                         icon: "checklist"),
                SiteLink(title: "Granite State Archive",
                         detail: "Every public record, statute and cited report behind this newsroom, free to download.",
                         url: GSR.link("/archive/"),
                         icon: "archivebox"),
                SiteLink(title: "NH Bill Tracker",
                         detail: "Every 2026 New Hampshire bill, where it stands, and the record behind it.",
                         url: GSR.link("/nh-bill-tracker/"),
                         icon: "scroll"),
                SiteLink(title: "All tools, and what each one does",
                         detail: "The full list on the site.",
                         url: GSR.link("/2026/09/29/gsr-tools/"),
                         icon: "square.grid.2x2")
            ]
        case .takePart:
            return [
                SiteDirectory.voice,
                SiteLink(title: "Community",
                         detail: "Posts and photos from Granite State Report readers.",
                         url: GSR.link("/community/"),
                         icon: "person.2"),
                SiteDirectory.board,
                SiteLink(title: "Coalitions for change",
                         detail: "Verified N.H. residents organizing on one public problem.",
                         url: GSR.link("/coalitions/"),
                         icon: "person.3"),
                SiteLink(title: "Submit a story",
                         detail: "Send your reporting. Nothing runs until it is checked.",
                         url: GSR.link("/submit-a-story/"),
                         icon: "square.and.arrow.up"),
                SiteLink(title: "People",
                         detail: "Find readers and officeholders, and follow them.",
                         url: GSR.link("/people/"),
                         icon: "person.crop.circle"),
                SiteLink(title: "NH officials",
                         detail: "Every seat in state government and who holds it.",
                         url: GSR.link("/officials/"),
                         icon: "building.columns"),
                SiteLink(title: "Granite State Honors",
                         detail: "Free quarterly honors for New Hampshire educators, officers, first responders, business owners and volunteers.",
                         url: GSR.link("/honors/"),
                         icon: "rosette")
            ]
        case .editor:
            return [
                SiteLink(title: "Email",
                         detail: GSR.email,
                         url: GSR.emailURL,
                         icon: "envelope",
                         opensOutside: true),
                SiteLink(title: "Signal, encrypted",
                         detail: GSR.signalName,
                         url: GSR.signalURL,
                         icon: "lock.shield",
                         opensOutside: true),
                SiteLink(title: "Call",
                         detail: GSR.phoneDisplay,
                         url: GSR.phoneURL,
                         icon: "phone",
                         opensOutside: true),
                SiteLink(title: "Send a tip on the site",
                         detail: "The tip form, with the mailing address.",
                         url: GSR.link("/tips/"),
                         icon: "lightbulb")
            ]
        }
    }
}
