//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SRGDataProviderModel

enum ContentList: Hashable {
    case tvTopics
    case latestMediasForTopic(SRGTopic)
    case tvShows
    case latestMediasForShow(SRGShow)
    case tvLatestMedias
    case tvLivestreams
    case tvScheduledLivestreams
    case liveCenterVideos
    case radioShows(radioChannel: RadioChannel)
    case radioLivestreams
    case radioLatestMedias(radioChannel: RadioChannel)

    enum Kind {
        case onDemand
        case livestreams
        case latestAudios
        case radioShows
    }

    var kind: Kind {
        switch self {
        case .tvTopics, .latestMediasForTopic, .tvShows, .latestMediasForShow, .tvLatestMedias:
            return .onDemand
        case .tvLivestreams, .tvScheduledLivestreams, .liveCenterVideos, .radioLivestreams:
            return .livestreams
        case .radioLatestMedias:
            return .latestAudios
        case .radioShows:
            return .radioShows
        }
    }

    var radioChannel: RadioChannel? {
        switch self {
        case let .radioLatestMedias(radioChannel: radioChannel), let .radioShows(radioChannel: radioChannel):
            return radioChannel
        default:
            return nil
        }
    }

    var name: String {
        switch self {
        case .tvTopics:
             return "TV Topics"
        case let .latestMediasForTopic(topic):
            return topic.title
        case .tvShows:
             return "TV Shows"
        case let .latestMediasForShow(show):
            return show.title
        case .tvLatestMedias:
             return "TV Latest Videos"
        case .tvLivestreams:
             return "TV Livestreams"
        case .tvScheduledLivestreams:
             return "Live Web"
        case .liveCenterVideos:
             return "Live Center"
        case let .radioShows(radioChannel: radioChannel):
            return radioChannel.name
        case .radioLivestreams:
             return "Radio Livestreams"
        case let .radioLatestMedias(radioChannel: radioChannel):
            return radioChannel.name
        }
    }

    var pageName: String {
        switch self {
        case .tvTopics:
             return "tv-topics"
        case let .latestMediasForTopic(topic):
            return topic.title
        case .tvShows:
             return "tv-shows"
        case let .latestMediasForShow(show):
            return show.title
        case .tvLatestMedias:
             return "tv-latest-videos"
        case .tvLivestreams:
             return "tv-livestreams"
        case .tvScheduledLivestreams:
             return "live-web"
        case .liveCenterVideos:
             return "live-center"
        case .radioShows:
            return "shows"
        case .radioLivestreams:
             return "radio-livestreams"
        case .radioLatestMedias:
            return "latest-audios"
        }
    }

    var pageLevels: [String] {
        ["lists"] + pageSublevels
    }

    private var pageSublevels: [String] {
        switch self {
        case .latestMediasForTopic:
            return ["topics"]
        case .latestMediasForShow:
            return ["shows"]
        case let .radioShows(radioChannel: radioChannel), let .radioLatestMedias(radioChannel: radioChannel):
            return [radioChannel.name]
        default:
            return []
        }
    }
}

extension ContentList: Identifiable {
    var id: String {
        switch self {
        case .tvTopics:
             return "tvTopics"
        case let .latestMediasForTopic(topic):
            return "latestMediasForTopic_\(topic.urn)"
        case .tvShows:
             return "tvShows"
        case let .latestMediasForShow(show):
            return "latestMediasForShow_\(show.urn)"
        case .tvLatestMedias:
             return "tvLatestMedias"
        case .tvLivestreams:
             return "tvLivestreams"
        case .tvScheduledLivestreams:
             return "tvScheduledLivestreams"
        case .liveCenterVideos:
             return "liveCenterVideos"
        case let .radioShows(radioChannel: radioChannel):
            return "radioShows_\(radioChannel.rawValue)"
        case .radioLivestreams:
             return "radioLivestreams"
        case let .radioLatestMedias(radioChannel: radioChannel):
            return "radioLatestMedias_\(radioChannel.rawValue)"
        }
    }
}

extension ContentList {
    struct Configuration: Hashable, Identifiable {
        let list: ContentList
        let vendor: SRGVendor

        var id: String {
            "\(list.id)_\(vendor.rawValue)"
        }

        var name: String {
            list.radioChannel?.name ?? vendor.name
        }
    }
}

extension ContentList.Configuration {
    private static let lists: [SRGVendor: [ContentList]] = [
        .RSI: [
            .tvTopics,
            .tvLatestMedias,
            .tvShows,
            .tvLivestreams,
            .radioLivestreams,
            .liveCenterVideos,
            .tvScheduledLivestreams,
            .radioShows(radioChannel: .RSIReteUno),
            .radioShows(radioChannel: .RSIReteDue),
            .radioShows(radioChannel: .RSIReteTre),
            .radioLatestMedias(radioChannel: .RSIReteUno),
            .radioLatestMedias(radioChannel: .RSIReteDue),
            .radioLatestMedias(radioChannel: .RSIReteTre),
        ],
        .RTR: [
            .tvTopics,
            .tvLatestMedias,
            .tvShows,
            .tvLivestreams,
            .radioLivestreams,
            .tvScheduledLivestreams,
            .radioShows(radioChannel: .RTR),
            .radioLatestMedias(radioChannel: .RTR),
        ],
        .RTS: [
            .tvTopics,
            .tvLatestMedias,
            .tvShows,
            .tvLivestreams,
            .radioLivestreams,
            .liveCenterVideos,
            .tvScheduledLivestreams,
            .radioShows(radioChannel: .RTSLaPremiere),
            .radioShows(radioChannel: .RTSEspace2),
            .radioShows(radioChannel: .RTSCouleur3),
            .radioShows(radioChannel: .RTSOptionMusique),
            .radioShows(radioChannel: .RTSPodcastsOriginaux),
            .radioLatestMedias(radioChannel: .RTSLaPremiere),
            .radioLatestMedias(radioChannel: .RTSEspace2),
            .radioLatestMedias(radioChannel: .RTSCouleur3),
            .radioLatestMedias(radioChannel: .RTSOptionMusique),
            .radioLatestMedias(radioChannel: .RTSPodcastsOriginaux),
        ],
        .SRF: [
            .tvTopics,
            .tvLatestMedias,
            .tvShows,
            .tvLivestreams,
            .radioLivestreams,
            .liveCenterVideos,
            .tvScheduledLivestreams,
            .radioShows(radioChannel: .SRF1),
            .radioShows(radioChannel: .SRF2Kultur),
            .radioShows(radioChannel: .SRF3),
            .radioShows(radioChannel: .SRF4News),
            .radioShows(radioChannel: .SRFMusikwelle),
            .radioShows(radioChannel: .SRFVirus),
            .radioLatestMedias(radioChannel: .SRF1),
            .radioLatestMedias(radioChannel: .SRF2Kultur),
            .radioLatestMedias(radioChannel: .SRF3),
            .radioLatestMedias(radioChannel: .SRF4News),
            .radioLatestMedias(radioChannel: .SRFMusikwelle),
            .radioLatestMedias(radioChannel: .SRFVirus),
        ],
    ]

    static func configurations(for vendor: SRGVendor) -> [Self] {
        guard let list = lists[vendor] else { return [] }
        return list.map { Self(list: $0, vendor: vendor) }
    }
}
