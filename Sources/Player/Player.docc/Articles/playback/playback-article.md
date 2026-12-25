# Playback

@Metadata {
    @PageColor(purple)
    @PageImage(purpose: card, source: playback-card, alt: "A clapperboard image.")
}

Play audio and video content with ease.

## Overview

Use a ``Player`` to manage playback of one or more media items sequentially, and receive automatic updates about playback state changes.

> Important: ``Player`` is built on [AVFoundation](https://developer.apple.com/documentation/avfoundation), meaning it supports media formats like QuickTime movies, MP3 audio files, and audiovisual streams delivered via [HTTP Live Streaming](https://developer.apple.com/documentation/http-live-streaming/hls-authoring-specification-for-apple-devices).

## Create a player

You can initialize a player with or without media items. Since ``Player`` conforms to [`ObservableObject`](https://developer.apple.com/documentation/combine/observableobject), it should be stored as a [`StateObject`](https://developer.apple.com/documentation/swiftui/stateobject) within a SwiftUI view. This ensures the player’s lifecycle aligns with the view and that UI updates automatically reflect changes in playback state.

@TabNavigator {
    @Tab("No Items") {
        Create an empty player and add items later as needed.

        ```swift
        struct PlayerView: View {
            @StateObject private var player = Player()
        }
        ```
    }

    @Tab("Single Item") {
        Initialize a player with a single media item.

        ```swift
        struct PlayerView: View {
            @StateObject private var player = Player(
                item: .simple(url: URL(string: "https://server.com/stream.m3u8")!)
            )
        }
        ```
    }

    @Tab("Multiple Items") {
        Initialize a player with multiple media items from different sources.

        ```swift
        struct PlayerView: View {
            @StateObject private var player = Player(items: [
                .simple(url: URL(string: "https://server.com/stream.m3u8")!),
                .simple(url: URL(string: "https://server.com/stream.m3u8")!)
            ])
        }
        ```
    }
}

> Tip: For more details on observing player state updates, refer to the <doc:state-observation-article> article.

## Configure the player

Customize the player during initialization by providing a ``PlayerConfiguration`` object. Note that configuration settings are immutable after the player has been created.

## Load custom content

When your content is retrieved dynamically, such as from a web service, you can create custom player items by implementing an asset loader tailored to your needs.

Follow these steps:

1. Create a type (typically an enum) that conforms to ``AssetLoader``.
2. Define an associated ``AssetLoader/Input`` type that encapsulates all the information required to load the asset.
3. Implement ``AssetLoader/metadataPublisher(for:)`` to fetch metadata for a given input. If you prefer async/await, conform to ``AsyncAssetLoader`` and implement ``AsyncAssetLoader/metadata(for:)`` instead.
4. Implement ``AssetLoader/asset(from:metadata:)`` to build an ``Asset`` from available input and metadata.
5. Implement ``AssetLoader/playerMetadata(from:metadata:)`` to transform the loaded asset metadata into ``PlayerMetadata`` understood by the player. For more details, see <doc:metadata-article>.
6. Create a ``PlayerItem`` using ``PlayerItem/init(assetLoaderType:input:trackerAdapters:)`` to load content through your custom asset loader.

For improved ergonomics, consider adding a convenience initializer in a dedicated ``PlayerItem`` extension that exposes a more streamlined API based on your input parameters.

## Start playback

A newly created player begins in a paused state. To start playback, call ``Player/play()``, typically when the associated user interface appears. Below are examples of basic video playback layouts:

<!-- markdownlint-disable MD034 -->
@TabNavigator {
    @Tab("Default Start Position") {
        ```swift
        struct PlayerView: View {
            @StateObject private var player = Player(
                item: .simple(url: URL(string: "https://server.com/stream.m3u8")!)
            )

            var body: some View {
                VideoView(player: player)
                    .onAppear(perform: player.play)
            }
        }
        ```
    }

    @Tab("Specific Start Position") {
        ```swift
        enum StartTimeAssetProvider: URLAssetLoaderProvider {
            static func asset(from input: URLInput<CMTime>, metadata: AssetMetadata<CMTime>) -> Asset {
                .simple(url: input.url, configuration: .init(position: at(metadata.customData)))
            }
        }

        struct PlayerView: View {
            @StateObject private var player = Player(
                item: .custom(
                    assetProviderType: StartTimeAssetProvider.self,
                    url: URL(string: "https://server.com/stream.m3u8")!,
                    metadata: .init(customData: CMTime(value: 10, timescale: 1))
                )
            )

            var body: some View {
                VideoView(player: player)
                    .onAppear(perform: player.play)
            }
        }
        ```
    }
}
<!-- markdownlint-restore -->

## Support background video playback

To support video playback in the background, set the [`audiovisualBackgroundPlaybackPolicy`](https://developer.apple.com/documentation/avfoundation/avplayer/3787548-audiovisualbackgroundplaybackpol) to `.continuesIfPossible`.

However, implementing <doc:picture-in-picture-article> generally offers a better user experience for video content compared to background playback. In such cases, it’s recommended to keep the default `.automatic` setting.

## Manage playlists

The ``Player`` supports queue-based playback, allowing you to manage multiple player items in a playlist. You can load multiple items at once, append or prepend items, and navigate through the queue with ease.

### Add and remove items

The playback queue can be accessed via the ``Player/items`` property. You can modify the queue using the API to append, prepend, insert, or remove items as needed.

@TabNavigator {
    @Tab("Append") {
        Add a new item to the back of the queue.

        ```swift
        player.append(.simple(url: URL(string: "https://server.com/stream.m3u8")!))
        ```
    }

    @Tab("Prepend") {
        Add a new item to the front of the queue.

        ```swift
        player.prepend(.simple(url: URL(string: "https://server.com/stream.m3u8")!))
        ```
    }

    @Tab("Insert") {
        Insert before or after an `item` in the queue.

        ```swift
        player.insert(.simple(url: URL(string: "https://server.com/stream_1.m3u8")!), before: item)
        player.insert(.simple(url: URL(string: "https://server.com/stream_2.m3u8")!), after: item)
        ```
    }

    @Tab("Remove") {
        Remove a specific `item` from the queue.

        ```swift
        player.remove(item)
        ```
    }

    @Tab("Remove All") {
        Clear the entire queue.

        ```swift
        player.removeAllItems()
        ```
    }
}

### Navigate items

You can programmatically navigate through the playlist, moving forward to the next item or backward to the previous item as needed.

@TabNavigator {
    @Tab("Next Item") {
        Checks whether we can advance, and if so, moves to the next item.

        ```swift
        if player.canAdvanceToNextItem() {
            player.advanceToNextItem()
        }
        ```
    }

    @Tab("Previous Item") {
        Checks whether we can return, and if so, moves to the previous item.

        ```swift
        if player.canReturnToPreviousItem() {
            player.returnToPreviousItem()
        }
        ```
    }
}
